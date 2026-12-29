import 'dart:convert';
import 'dart:math';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../models.dart';

/// Client for https://api.railradar.in (free tier: 500 requests/month).
///
/// When no API key is stored, or a request fails, the service falls back to
/// built-in demo data so the app always renders something useful.
class RailRadarApi {
  static const String baseUrl = 'https://api.railradar.in/';
  static const String keyPref = 'railradar_api_key';

  String? apiKey;
  final http.Client _client = http.Client();

  RailRadarApi({this.apiKey});

  static Future<RailRadarApi> fromPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    return RailRadarApi(apiKey: prefs.getString(keyPref));
  }

  Future<void> setApiKey(String key) async {
    apiKey = key.trim().isEmpty ? null : key.trim();
    final prefs = await SharedPreferences.getInstance();
    if (apiKey == null) {
      await prefs.remove(keyPref);
    } else {
      await prefs.setString(keyPref, apiKey!);
    }
  }

  Map<String, String> get _headers => {
        'Accept': 'application/json',
        if (apiKey != null && apiKey!.isNotEmpty)
          'Authorization': 'Bearer $apiKey',
      };

  Future<Map<String, dynamic>?> _get(String path) async {
    try {
      final uri = Uri.parse(baseUrl + path);
      final res =
          await _client.get(uri, headers: _headers).timeout(const Duration(seconds: 15));
      if (res.statusCode != 200) return null;
      final body = jsonDecode(utf8.decode(res.bodyBytes));
      if (body is Map<String, dynamic>) return body;
      return null;
    } catch (_) {
      return null;
    }
  }

  /// Live status of a train. Falls back to demo data when unavailable.
  Future<LiveTrainStatus> getLiveStatus(String trainNumber) async {
    final body = await _get('trains/$trainNumber/live');
    final data = body?['data'];
    if (body?['success'] == true && data is Map<String, dynamic>) {
      final stations = await getRoute(trainNumber);
      var seq = asInt(data['current_station_sequence']);
      var nextSeq = asInt(data['next_station_sequence']);
      double progress = 0.3;
      if (stations.stations.isNotEmpty) {
        final total = stations.stations.length;
        if (nextSeq <= seq) nextSeq = seq + 1;
        if (nextSeq < total) {
          progress = (seq + 0.5) / total;
        }
      }
      return LiveTrainStatus(
        trainNumber: '${data['train_number'] ?? trainNumber}',
        trainName: data['train_name'] ?? 'Unknown Train',
        currentStation: data['current_station'] ?? 'Unknown',
        currentStationCode: data['current_station_code'] ?? '--',
        currentStationSequence: seq,
        lastStation: data['last_station'],
        nextStation: data['next_station'],
        nextStationSequence: nextSeq,
        isRunning: data['is_running'] ?? true,
        isCancelled: data['is_cancelled'] ?? false,
        delayMinutes: asInt(data['delay_minutes']),
        estimatedArrivalNext: data['estimated_arrival_next'],
        source: data['source'] ?? 'Unknown',
        destination: data['destination'] ?? 'Unknown',
        date: data['date'] ?? 'Today',
        updatedAt: (data['updated_at'] as num?)?.toInt() ?? 0,
        progress: progress.clamp(0.05, 0.95).toDouble(),
      );
    }
    return _demoLive(trainNumber);
  }

  /// Full route of a train. Falls back to demo data when unavailable.
  Future<TrainRoute> getRoute(String trainNumber) async {
    final body = await _get('trains/$trainNumber/route');
    final data = body?['data'];
    if (body?['success'] == true && data is Map<String, dynamic>) {
      final list = (data['stations'] as List?) ?? const [];
      return TrainRoute(
        trainNumber: '${data['train_number'] ?? trainNumber}',
        trainName: data['train_name'] ?? 'Unknown Train',
        source: data['source'] ?? 'Unknown',
        sourceCode: data['source_code'] ?? '--',
        destination: data['destination'] ?? 'Unknown',
        destinationCode: data['destination_code'] ?? '--',
        totalDistanceKm: asInt(data['total_distance_km']),
        stations: [
          for (var i = 0; i < list.length; i++)
            if (list[i] is Map<String, dynamic>)
              Station.fromJson(list[i] as Map<String, dynamic>, i),
        ],
        daysOfWeek: ((data['days_of_week'] as List?) ?? const [])
            .map<String>((e) => '$e')
            .toList(),
      );
    }
    return _demoRoute(trainNumber);
  }

  /// Trains running between two stations. Falls back to demo data when unavailable.
  Future<List<TrainSearchResult>> searchBetween(String from, String to) async {
    final body = await _get('trains/between/$from/$to');
    final data = body?['data'];
    if (body?['success'] == true && data is List) {
      return data
          .whereType<Map<String, dynamic>>()
          .map(TrainSearchResult.fromJson)
          .toList();
    }
    return _demoSearch(from, to);
  }

  // ---------------------------------------------------------------- demo data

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
            distanceKm: (i * (70 + rng.nextInt(20))),
            scheduledArrival: '${(6 + i) % 24}:${(i * 13) % 60}'.padLeft(5, '0'),
            scheduledDeparture: '${(6 + i) % 24}:${(i * 13 + 5) % 60}'.padLeft(5, '0'),
            delayMinutes: rng.nextBool() ? 0 : rng.nextInt(30),
            day: i < 6 ? 1 : 2,
            sequence: i,
          ),
      ],
      daysOfWeek: ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'],
    );
  }

  LiveTrainStatus _demoLive(String trainNumber) {
    final rng = Random(trainNumber.hashCode);
    final seq = 2 + rng.nextInt(_demoStations.length - 4);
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
      estimatedArrivalNext:
          '${(8 + seq) % 24}:${(seq * 17) % 60}'.padLeft(5, '0'),
      source: _demoStations.first.first,
      destination: _demoStations.last.first,
      date: 'Today',
      updatedAt: DateTime.now().millisecondsSinceEpoch,
      progress: (seq + 0.5) / _demoStations.length,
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
