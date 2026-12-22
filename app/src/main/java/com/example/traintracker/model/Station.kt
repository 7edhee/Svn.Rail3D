package com.example.traintracker.model

/**
 * A single station on a train's route.
 *
 * @property stationName name of the station
 * @property stationCode Indian Railways station code (e.g., NDLS, BCT)
 * @property distanceKm distance from source station in kilometres
 * @property scheduledArrival scheduled arrival time (HH:mm), null for source
 * @property scheduledDeparture scheduled departure time (HH:mm), null for destination
 * @property actualArrival actual/expected arrival time (HH:mm)
 * @property actualDeparture actual/expected departure time (HH:mm)
 * @property delayMinutes delay in minutes (0 = on time)
 * @property day day of journey (1-based) when train reaches this station
 * @property sequence order index along the route
 */
data class Station(
    val stationName: String,
    val stationCode: String,
    val distanceKm: Int,
    val scheduledArrival: String?,
    val scheduledDeparture: String?,
    val actualArrival: String?,
    val actualDeparture: String?,
    val delayMinutes: Int = 0,
    val day: Int = 1,
    val sequence: Int = 0
) {
    val isSource: Boolean get() = scheduledArrival == null
    val isDestination: Boolean get() = scheduledDeparture == null
    val statusText: String
        get() = when {
            delayMinutes > 0 -> "Delayed ${delayMinutes} min"
            else -> "On time"
        }
}

/**
 * Current live running status of a train.
 */
data class LiveTrainStatus(
    val trainNumber: String,
    val trainName: String,
    val currentStation: String,
    val currentStationCode: String,
    val currentStationSequence: Int,
    val lastStation: String?,
    val nextStation: String?,
    val nextStationSequence: Int,
    val isRunning: Boolean,
    val isCancelled: Boolean,
    val delayMinutes: Int,
    val estimatedArrivalNext: String?,
    val source: String,
    val destination: String,
    val date: String,
    val updatedAt: Long = System.currentTimeMillis()
)

/**
 * Full train route with live status.
 */
data class TrainRoute(
    val trainNumber: String,
    val trainName: String,
    val source: String,
    val sourceCode: String,
    val destination: String,
    val destinationCode: String,
    val totalDistanceKm: Int,
    val stations: List<Station>,
    val liveStatus: LiveTrainStatus?,
    val daysOfWeek: List<String> = emptyList()
)

/**
 * Search result for trains between two stations.
 */
data class TrainSearchResult(
    val trainNumber: String,
    val trainName: String,
    val source: String,
    val destination: String,
    val departureTime: String,
    val arrivalTime: String,
    val travelDuration: String,
    val availableClasses: List<String> = emptyList()
)
