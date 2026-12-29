/// Lenient int conversion for JSON values that may arrive as num.
int asInt(dynamic v, {int fallback = 0}) =>
    v is num ? v.toInt() : (v is String ? int.tryParse(v) ?? fallback : fallback);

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
  });

  factory Station.fromJson(Map<String, dynamic> j, int index) => Station(
        stationName: j['station_name'] ?? j['stationName'] ?? 'Unknown Station',
        stationCode: j['station_code'] ?? j['stationCode'] ?? '--',
        distanceKm: asInt(j['distance_km'] ?? j['distanceKm']),
        scheduledArrival: j['scheduled_arrival'] ?? j['scheduledArrival'],
        scheduledDeparture: j['scheduled_departure'] ?? j['scheduledDeparture'],
        actualArrival: j['actual_arrival'] ?? j['actualArrival'],
        actualDeparture: j['actual_departure'] ?? j['actualDeparture'],
        delayMinutes: asInt(j['delay_minutes'] ?? j['delayMinutes']),
        day: asInt(j['day'], fallback: 1),
        sequence: asInt(j['sequence'], fallback: index),
      );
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

  /// Fractional progress along the route (0..1) when derivable.
  final double progress;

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

  factory TrainSearchResult.fromJson(Map<String, dynamic> j) => TrainSearchResult(
        trainNumber: '${j['train_number'] ?? j['trainNumber'] ?? ''}',
        trainName: j['train_name'] ?? j['trainName'] ?? 'Unknown Train',
        source: j['source'] ?? 'Unknown',
        destination: j['destination'] ?? 'Unknown',
        departureTime: '${j['departure_time'] ?? j['departureTime'] ?? '--'}',
        arrivalTime: '${j['arrival_time'] ?? j['arrivalTime'] ?? '--'}',
        travelDuration: '${j['travel_duration'] ?? j['travelDuration'] ?? '--'}',
        availableClasses: (j['available_classes'] ?? j['availableClasses'] ?? [])
            .map<String>((e) => '$e')
            .toList(),
      );
}
