/// Lenient int conversion for JSON values that may arrive as num.
int asInt(dynamic v, {int fallback = 0}) =>
    v is num ? v.toInt() : (v is String ? int.tryParse(v) ?? fallback : fallback);

/// Lenient double conversion for JSON values that may arrive as num/string.
double asDouble(dynamic v, {double fallback = 0}) => v is num
    ? v.toDouble()
    : (v is String ? double.tryParse(v) ?? fallback : fallback);

class Station {
  final String stationName;
  final String stationCode;
  final int distanceKm;
  final String? scheduledArrival;
  final String? scheduledDeparture;
  final String? actualArrival;
  final String? actualDeparture;
  final int delayMinutes;
  final int day;
  final int sequence;
  final String? platform;

  Station({
    required this.stationName,
    required this.stationCode,
    required this.distanceKm,
    this.scheduledArrival,
    this.scheduledDeparture,
    this.actualArrival,
    this.actualDeparture,
    this.delayMinutes = 0,
    this.day = 1,
    this.sequence = 0,
    this.platform,
  });

  /// RailKit `route[]` entry from `/api/v1/trains/{no}/info`.
  factory Station.fromRailKit(Map<String, dynamic> j, int index) {
    String? time(dynamic v) {
      final s = '${v ?? ''}'.trim();
      return s.isEmpty || s == '--' ? null : s;
    }

    return Station(
      stationName: j['stnName'] ?? 'Unknown Station',
      stationCode: j['stnCode'] ?? '--',
      distanceKm: asInt(j['distance']),
      scheduledArrival: time(j['arrival']),
      scheduledDeparture: time(j['departure']),
      delayMinutes: asInt(j['delayMinutes']),
      day: asInt(j['day'], fallback: 1),
      sequence: index,
      platform: j['platform']?.toString(),
    );
  }
}

class TrainRoute {
  final String trainNumber;
  final String trainName;
  final String source;
  final String sourceCode;
  final String destination;
  final String destinationCode;
  final int totalDistanceKm;
  final List<Station> stations;
  final List<String> daysOfWeek;

  TrainRoute({
    required this.trainNumber,
    required this.trainName,
    required this.source,
    required this.sourceCode,
    required this.destination,
    required this.destinationCode,
    required this.totalDistanceKm,
    required this.stations,
    this.daysOfWeek = const [],
  });

  /// Convert RailKit `running_days` bitmask ("1111111", Mon-first) to names.
  static List<String> daysFromMask(String mask) {
    const names = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final out = <String>[];
    for (var i = 0; i < 7 && i < mask.length; i++) {
      if (mask[i] == '1') out.add(names[i]);
    }
    return out;
  }
}

class LiveTrainStatus {
  final String trainNumber;
  final String trainName;
  final String currentStation;
  final String currentStationCode;
  final int currentStationSequence;
  final String? lastStation;
  final String? nextStation;
  final int nextStationSequence;
  final bool isRunning;
  final bool isCancelled;
  final int delayMinutes;
  final String? estimatedArrivalNext;
  final String source;
  final String destination;
  final String date;
  final int updatedAt;

  /// Fractional progress along the route (0..1).
  final double progress;

  /// Human-readable status line from the provider (e.g.
  /// "Departed from VADODARA MARSHALLING(BRCY) at 21:37 29-Dec").
  final String statusNote;

  /// Distance covered / remaining, in km.
  final double currentDistanceKm;
  final double distanceRemainingKm;

  /// Last provider update timestamp, e.g. "29-Dec-2026 21:37".
  final String lastUpdate;

  LiveTrainStatus({
    required this.trainNumber,
    required this.trainName,
    required this.currentStation,
    required this.currentStationCode,
    this.currentStationSequence = 0,
    this.lastStation,
    this.nextStation,
    this.nextStationSequence = 0,
    this.isRunning = true,
    this.isCancelled = false,
    this.delayMinutes = 0,
    this.estimatedArrivalNext,
    required this.source,
    required this.destination,
    this.date = 'Today',
    this.updatedAt = 0,
    this.progress = 0.3,
    this.statusNote = '',
    this.currentDistanceKm = 0,
    this.distanceRemainingKm = 0,
    this.lastUpdate = '',
  });
}

class TrainSearchResult {
  final String trainNumber;
  final String trainName;
  final String source;
  final String destination;
  final String departureTime;
  final String arrivalTime;
  final String travelDuration;
  final List<String> availableClasses;

  TrainSearchResult({
    required this.trainNumber,
    required this.trainName,
    required this.source,
    required this.destination,
    required this.departureTime,
    required this.arrivalTime,
    required this.travelDuration,
    this.availableClasses = const [],
  });

  /// RailKit `between` entry from `/api/v1/trains/between/{from}/{to}`.
  factory TrainSearchResult.fromRailKit(Map<String, dynamic> j) =>
      TrainSearchResult(
        trainNumber: '${j['train_no'] ?? ''}',
        trainName: j['train_name'] ?? 'Unknown Train',
        source: j['from_stn_name'] ?? j['source_stn_name'] ?? 'Unknown',
        destination: j['to_stn_name'] ?? j['dstn_stn_name'] ?? 'Unknown',
        departureTime: '${j['from_time'] ?? '--'}',
        arrivalTime: '${j['to_time'] ?? '--'}',
        travelDuration: '${j['travel_time'] ?? '--'}',
        availableClasses: '${j['classes_of_travel'] ?? ''}'
            .split(',')
            .map((e) => e.trim())
            .where((e) => e.isNotEmpty)
            .toList(),
      );
}
