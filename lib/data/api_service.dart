import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../models.dart';

/// Client for the RailKit Indian Railways API (https://railkit.in).
///
/// Requests are signed per the RailKit SDK scheme:
///   HMAC-SHA256(secret, [METHOD, path, ts, nonce, payloadSha256, apiKey]
///       .join("\n"))
/// and sent with the `x-irctc-sdk-*` headers.
///
/// The free tier allows only 50 requests / month, so this client caches
/// routes (they rarely change) and short-circuits repeat live lookups
/// within [liveCacheTtl]. When a request fails, built-in demo data keeps
/// the app usable.
class RailKitApi {
  static const String baseUrl = 'https://api.railkit.in';
  static const String keyPref = 'railkit_api_key';

  /// Signing secret embedded in the official RailKit SDK
  /// (github.com/RAJIV81205/RailKit). Required on every request.
  static const String _signingSecret =
      '97c56e08b27b161124f88acd4f24d1bd50f48075f11dc23b9ea6c0bc9b2f8794';

  static const String _emptySha256 =
      'e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855';

  /// Repeat live lookups for the same train within this window are served
  /// from cache (protects the 50 req/month free quota).
  static const Duration liveCacheTtl = Duration(seconds: 60);

  String? _customKey;
  String get apiKey =>
      (_customKey != null && _customKey!.isNotEmpty)
          ? _customKey!
          : 'railkit_5833b03ccc00ce70e06a3f014b403b1b9e36334fdd53b707';
  bool get hasCustomKey => _customKey != null && _customKey!.isNotEmpty;

  final http.Client _client = http.Client();
  final Random _rng = Random.secure();

  // caches
  final Map<String, TrainRoute> _routeCache = {};
  final Map<String, ({LiveTrainStatus status, DateTime at})> _liveCache = {};
  final Map<String, List<TrainSearchResult>> _searchCache = {};

  RailKitApi({String? apiKey}) {
    if (apiKey != null && apiKey.isNotEmpty) _customKey = apiKey;
  }

  static Future<RailKitApi> fromPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    return RailKitApi(apiKey: prefs.getString(keyPref));
  }

  Future<void> setApiKey(String key) async {
    _customKey = key.trim().isEmpty ? null : key.trim();
    final prefs = await SharedPreferences.getInstance();
    if (_customKey == null) {
      await prefs.remove(keyPref);
    } else {
      await prefs.setString(keyPref, _customKey!);
    }
  }

  /// Adopt a key loaded elsewhere (e.g. [fromPrefs]) without touching
  /// SharedPreferences.
  void apiKeyOverride(String? key) {
    _customKey = (key != null && key.isNotEmpty) ? key : null;
  }

  // ---------------------------------------------------------------- signing

  String _randomHex(int bytes) {
    final b = List<int>.generate(bytes, (_) => _rng.nextInt(256));
    return b.map((x) => x.toRadixString(16).padLeft(2, '0')).join();
  }

  Map<String, String> _signedHeaders(String method, String path) {
    final ts = DateTime.now().millisecondsSinceEpoch.toString();
    final nonce = _randomHex(32);
    final payloadHash = _emptySha256; // GET requests have no body
    final message = [method.toUpperCase(), path, ts, nonce, payloadHash, apiKey]
        .join('\n');
    final signature =
        Hmac(sha256, utf8.encode(_signingSecret)).convert(utf8.encode(message));
    return {
      'accept': 'application/json',
      'x-api-key': apiKey,
      'x-irctc-sdk-nonce': nonce,
      'x-irctc-sdk-payload-sha256': payloadHash,
      'x-irctc-sdk-signature': signature.toString(),
      'x-irctc-sdk-ts': ts,
      'x-irctc-sdk-version': '1',
    };
  }

  /// Returns `data` on success, null on any failure.
  Future<dynamic> _getData(String path) async {
    try {
      final uri = Uri.parse(baseUrl + path);
      final res = await _client
          .get(uri, headers: _signedHeaders('GET', path))
          .timeout(const Duration(seconds: 20));
      if (res.statusCode != 200) return null;
      final body = jsonDecode(utf8.decode(res.bodyBytes));
      if (body is Map<String, dynamic> && body['success'] == true) {
        return body['data'];
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  static String _istDate(DateTime d) {
    final ist = d.toUtc().add(const Duration(hours: 5, minutes: 30));
    String two(int v) => v.toString().padLeft(2, '0');
    return '${two(ist.day)}-${two(ist.month)}-${ist.year}';
  }

  // ------------------------------------------------------------- endpoints

  /// Live status of a train. Tries today, then yesterday (overnight
  /// trains) — at most 2 requests. Falls back to demo data.
  Future<LiveTrainStatus> getLiveStatus(String trainNumber) async {
    final cached = _liveCache[trainNumber];
    if (cached != null && DateTime.now().difference(cached.at) < liveCacheTtl) {
      return cached.status;
    }

    LiveTrainStatus? mapped;
    final now = DateTime.now();
    for (var back = 0; back < 2; back++) {
      final data =
          await _getData('/api/v1/trains/$trainNumber/live/${_istDate(now.subtract(Duration(days: back)))}');
      if (data is Map<String, dynamic>) {
        mapped = _mapLive(data, trainNumber);
        if (mapped != null) break;
      }
    }

    final status = mapped ?? _demoLive(trainNumber);
    _liveCache[trainNumber] = (status: status, at: DateTime.now());
    return status;
  }

  /// Full route of a train (cached — schedules rarely change).
  Future<TrainRoute> getRoute(String trainNumber) async {
    final cached = _routeCache[trainNumber];
    if (cached != null) return cached;

    final data = await _getData('/api/v1/trains/$trainNumber/info');
    TrainRoute? route;
    if (data is Map<String, dynamic>) {
      route = _mapRoute(data, trainNumber);
    }
    route ??= _demoRoute(trainNumber);
    _routeCache[trainNumber] = route;
    return route;
  }

  /// Trains running between two station codes (cached per pair).
  Future<List<TrainSearchResult>> searchBetween(String from, String to) async {
    final key = '$from>$to';
    final cached = _searchCache[key];
    if (cached != null) return cached;

    final data = await _getData('/api/v1/trains/between/$from/$to');
    List<TrainSearchResult> results;
    if (data is List) {
      results = data
          .whereType<Map<String, dynamic>>()
          .map(TrainSearchResult.fromRailKit)
          .toList();
    } else {
      results = _demoSearch(from, to);
    }
    _searchCache[key] = results;
    return results;
  }

  // ---------------------------------------------------------------- mapping

  LiveTrainStatus? _mapLive(Map<String, dynamic> data, String trainNumber) {
    final progress = data['progress'];
    final p = progress is Map<String, dynamic> ? progress : const {};
    final journeyStatus = '${p['journeyStatus'] ?? ''}'.toLowerCase();
    final statusNote = '${data['statusNote'] ?? ''}';

    final timeline = (data['timeline'] as List?)
            ?.whereType<Map<String, dynamic>>()
            .toList() ??
        const <Map<String, dynamic>>[];

    var currentIdx = timeline.indexWhere((t) => t['status'] == 'current');
    if (currentIdx < 0) {
      // No 'current' marker — fall back to distance-based position.
      final curKm = asDouble(p['currentDistanceKm']);
      currentIdx = timeline.indexWhere(
          (t) => asDouble(t['distanceKm'], fallback: -1) >= curKm);
      if (currentIdx < 0) currentIdx = timeline.isEmpty ? 0 : timeline.length - 1;
    }

    final current = timeline.isNotEmpty ? timeline[currentIdx] : null;

    // Nearest passed stoppage behind and upcoming stoppage ahead.
    String? lastStation;
    for (var i = currentIdx - 1; i >= 0; i--) {
      if (timeline[i]['type'] == 'stoppage') {
        lastStation = '${timeline[i]['stationName'] ?? ''}';
        break;
      }
    }
    String? nextStation;
    var nextIdx = currentIdx + 1;
    String? nextEta;
    for (; nextIdx < timeline.length; nextIdx++) {
      if (timeline[nextIdx]['type'] == 'stoppage') {
        nextStation = '${timeline[nextIdx]['stationName'] ?? ''}';
        final dep =
            (timeline[nextIdx]['departure'] as Map?)?['scheduled']?.toString() ??
                '';
        nextEta = dep.length >= 5 ? dep.substring(0, 5) : null;
        break;
      }
    }

    final percent = asDouble(p['percent']);
    final totalKm = asDouble(data['totalDistanceKm']);
    final currentKm = asDouble(p['currentDistanceKm']);

    final cancelled = journeyStatus.contains('cancel') ||
        statusNote.toLowerCase().contains('cancel');

    return LiveTrainStatus(
      trainNumber: '${data['trainNo'] ?? trainNumber}',
      trainName: '${data['trainName'] ?? 'Unknown Train'}',
      currentStation: '${current?['stationName'] ?? data['currentStationCode'] ?? 'Unknown'}',
      currentStationCode: '${data['currentStationCode'] ?? current?['stationCode'] ?? '--'}',
      currentStationSequence: currentIdx,
      lastStation: (lastStation == null || lastStation.isEmpty) ? null : lastStation,
      nextStation: (nextStation == null || nextStation.isEmpty) ? null : nextStation,
      nextStationSequence: nextIdx,
      isRunning: journeyStatus == 'running',
      isCancelled: cancelled,
      delayMinutes: asInt(data['trainDelay']),
      estimatedArrivalNext: nextEta,
      source: timeline.isNotEmpty
          ? '${timeline.first['stationName'] ?? 'Unknown'}'
          : 'Unknown',
      destination: timeline.isNotEmpty
          ? '${timeline.last['stationName'] ?? 'Unknown'}'
          : 'Unknown',
      date: '${data['date'] ?? 'Today'}',
      updatedAt: DateTime.now().millisecondsSinceEpoch,
      progress: (percent / 100).clamp(0.0, 1.0).toDouble(),
      statusNote: statusNote,
      currentDistanceKm: currentKm,
      distanceRemainingKm: asDouble(p['distanceRemainingKm'], fallback:
          totalKm > 0 ? totalKm - currentKm : 0),
      lastUpdate: '${data['lastUpdate'] ?? ''}',
    );
  }

  TrainRoute? _mapRoute(Map<String, dynamic> data, String trainNumber) {
    final info = data['trainInfo'];
    final list = data['route'];
    if (info is! Map<String, dynamic> || list is! List) return null;

    final mask = '${info['running_days'] ?? ''}';
    return TrainRoute(
      trainNumber: '${info['train_no'] ?? trainNumber}',
      trainName: '${info['train_name'] ?? 'Unknown Train'}',
      source: '${info['from_stn_name'] ?? 'Unknown'}',
      sourceCode: '${info['from_stn_code'] ?? '--'}',
      destination: '${info['to_stn_name'] ?? 'Unknown'}',
      destinationCode: '${info['to_stn_code'] ?? '--'}',
      totalDistanceKm: asInt(info['total_distance']),
      stations: [
        for (var i = 0; i < list.length; i++)
          if (list[i] is Map<String, dynamic>)
            Station.fromRailKit(list[i] as Map<String, dynamic>, i),
      ],
      daysOfWeek: TrainRoute.daysFromMask(mask),
    );
  }

  // ------------------------------------------------------------------ demo

  static const List<List<String>> _demoStations = [
    ['NEW DELHI', 'NDLS'],
    ['GHAZIABAD JN', 'GZB'],
    ['ALIGARH JN', 'ALJN'],
    ['ETAH', 'ETA'],
    ['FARRUKHABAD JN', 'FBD'],
    ['KANPUR CENTRAL', 'CNB'],
    ['UNNAO JN', 'ON'],
    ['LUCKNOW NR', 'LKO'],
    ['BARABANKI JN', 'BBK'],
    ['GONDA JN', 'GD'],
    ['GORAKHPUR JN', 'GKP'],
  ];

  TrainRoute _demoRoute(String trainNumber) {
    var running = 0;
    for (final ch in trainNumber.codeUnits) {
      running = (running * 31 + ch) & 0x7fffffff;
    }
    final rng = Random(running);
    final names = _demoStations;
    return TrainRoute(
      trainNumber: trainNumber,
      trainName: 'Demo Express ($trainNumber)',
      source: names.first.first,
      sourceCode: names.first.last,
      destination: names.last.first,
      destinationCode: names.last.last,
      totalDistanceKm: 600 + rng.nextInt(400),
      stations: [
        for (var i = 0; i < names.length; i++)
          Station(
            stationName: names[i][0],
            stationCode: names[i][1],
            distanceKm: i * (70 + rng.nextInt(20)),
            scheduledArrival:
                '${(6 + i) % 24}:${(i * 13) % 60}'.padLeft(5, '0'),
            scheduledDeparture:
                '${(6 + i) % 24}:${(i * 13 + 5) % 60}'.padLeft(5, '0'),
            delayMinutes: rng.nextBool() ? 0 : rng.nextInt(30),
            day: i < 6 ? 1 : 2,
            sequence: i,
            platform: '${1 + rng.nextInt(6)}',
          ),
      ],
      daysOfWeek: const ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'],
    );
  }

  LiveTrainStatus _demoLive(String trainNumber) {
    final rng = Random(trainNumber.hashCode);
    final seq = 2 + rng.nextInt(_demoStations.length - 4);
    final km = (seq * 75).toDouble();
    return LiveTrainStatus(
      trainNumber: trainNumber,
      trainName: 'Demo Express ($trainNumber)',
      currentStation: _demoStations[seq][0],
      currentStationCode: _demoStations[seq][1],
      currentStationSequence: seq,
      lastStation: _demoStations[seq - 1][0],
      nextStation: _demoStations[seq + 1][0],
      nextStationSequence: seq + 1,
      isRunning: true,
      isCancelled: false,
      delayMinutes: rng.nextBool() ? 0 : rng.nextInt(45),
      estimatedArrivalNext: '${(8 + seq) % 24}:${(seq * 17) % 60}'.padLeft(5, '0'),
      source: _demoStations.first.first,
      destination: _demoStations.last.first,
      date: 'Today',
      updatedAt: DateTime.now().millisecondsSinceEpoch,
      progress: (seq + 0.5) / _demoStations.length,
      statusNote: 'Demo data — set a RailKit API key for live trains',
      currentDistanceKm: km,
      distanceRemainingKm: 750 - km,
      lastUpdate: 'demo',
    );
  }

  List<TrainSearchResult> _demoSearch(String from, String to) {
    final rng = Random(from.hashCode ^ to.hashCode);
    return List.generate(5, (i) {
      final dep = 5 + i * 3;
      return TrainSearchResult(
        trainNumber: '${12000 + rng.nextInt(3000)}',
        trainName: '${from.toUpperCase()} ${to.toUpperCase()} Express ${i + 1}',
        source: from.toUpperCase(),
        destination: to.toUpperCase(),
        departureTime: '$dep:${(i * 15) % 60}'.padLeft(5, '0'),
        arrivalTime: '${dep + 6}:${(i * 15 + 25) % 60}'.padLeft(5, '0'),
        travelDuration: '${5 + i}:${(i * 20).toString().padLeft(2, '0')}',
        availableClasses: const ['SL', '3A', '2A'],
      );
    });
  }
}
