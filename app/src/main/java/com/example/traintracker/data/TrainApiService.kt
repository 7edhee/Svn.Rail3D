package com.example.traintracker.data

import com.example.traintracker.model.LiveTrainStatus
import com.example.traintracker.model.TrainRoute
import com.example.traintracker.model.TrainSearchResult
import com.example.traintracker.model.Station
import kotlinx.coroutines.flow.Flow
import kotlinx.coroutines.flow.flow
import kotlinx.coroutines.delay

interface TrainApiService {
    suspend fun getLiveStatus(trainNumber: String): LiveTrainStatus
    suspend fun getRoute(trainNumber: String): TrainRoute
    suspend fun searchTrains(sourceCode: String, destCode: String, date: String): List<TrainSearchResult>
    fun getLiveStatusFlow(trainNumber: String): Flow<LiveTrainStatus>
}

object MockTrainApiService : TrainApiService {

    private val routes = buildList {
        add(
            TrainRoute(
                trainNumber = "12301",
                trainName = "Howrah Rajdhani Express",
                source = "Howrah Junction",
                sourceCode = "HWH",
                destination = "New Delhi",
                destinationCode = "NDLS",
                totalDistanceKm = 1451,
                stations = listOf(
                    Station(stationName = "Howrah Junction", stationCode = "HWH", distanceKm = 0, scheduledArrival = null, scheduledDeparture = "16:55", actualArrival = "16:55", actualDeparture = "16:55", delayMinutes = 0, day = 1, sequence = 0),
                    Station(stationName = "Barddhaman Junction", stationCode = "BWN", distanceKm = 102, scheduledArrival = "17:48", scheduledDeparture = "17:50", actualArrival = "17:48", actualDeparture = "17:50", delayMinutes = 0, day = 1, sequence = 1),
                    Station(stationName = "Durgapur", stationCode = "DGR", distanceKm = 162, scheduledArrival = "18:28", scheduledDeparture = "18:30", actualArrival = "18:28", actualDeparture = "18:30", delayMinutes = 5, day = 1, sequence = 2),
                    Station(stationName = "Asansol Junction", stationCode = "ASN", distanceKm = 202, scheduledArrival = "18:55", scheduledDeparture = "19:00", actualArrival = "19:05", actualDeparture = "19:10", delayMinutes = 10, day = 1, sequence = 3),
                    Station(stationName = "Dhanbad Junction", stationCode = "DHN", distanceKm = 268, scheduledArrival = "19:40", scheduledDeparture = "19:45", actualArrival = "19:40", actualDeparture = "19:45", delayMinutes = 0, day = 1, sequence = 4),
                    Station(stationName = "Gaya Junction", stationCode = "GAYA", distanceKm = 409, scheduledArrival = "21:25", scheduledDeparture = "21:30", actualArrival = "21:25", actualDeparture = "21:30", delayMinutes = 0, day = 1, sequence = 5),
                    Station(stationName = "Pt. Deen Dayal Upadhyaya Jn", stationCode = "DDU", distanceKm = 473, scheduledArrival = "22:30", scheduledDeparture = "22:35", actualArrival = "22:30", actualDeparture = "22:35", delayMinutes = 5, day = 1, sequence = 6),
                    Station(stationName = "Varanasi Junction", stationCode = "BSB", distanceKm = 577, scheduledArrival = "00:15", scheduledDeparture = "00:20", actualArrival = "00:15", actualDeparture = "00:20", delayMinutes = 0, day = 2, sequence = 7),
                    Station(stationName = "Prayagraj Junction", stationCode = "PRYG", distanceKm = 635, scheduledArrival = "01:20", scheduledDeparture = "01:25", actualArrival = "01:25", actualDeparture = "01:30", delayMinutes = 10, day = 2, sequence = 8),
                    Station(stationName = "Kanpur Central", stationCode = "CNB", distanceKm = 736, scheduledArrival = "03:15", scheduledDeparture = "03:20", actualArrival = "03:20", actualDeparture = "03:25", delayMinutes = 15, day = 2, sequence = 9),
                    Station(stationName = "New Delhi", stationCode = "NDLS", distanceKm = 1451, scheduledArrival = "10:05", scheduledDeparture = null, actualArrival = "10:05", actualDeparture = null, delayMinutes = 0, day = 2, sequence = 10)
                ),
                liveStatus = LiveTrainStatus(
                    trainNumber = "12301",
                    trainName = "Howrah Rajdhani Express",
                    currentStation = "Durgapur",
                    currentStationCode = "DGR",
                    currentStationSequence = 2,
                    lastStation = "Barddhaman Junction",
                    nextStation = "Asansol Junction",
                    nextStationSequence = 3,
                    isRunning = true,
                    isCancelled = false,
                    delayMinutes = 5,
                    estimatedArrivalNext = "19:05",
                    source = "Howrah Junction",
                    destination = "New Delhi",
                    date = "21 Dec 2026"
                ),
                daysOfWeek = listOf("Mon", "Wed", "Fri", "Sun")
            )
        )

        add(
            TrainRoute(
                trainNumber = "12951",
                trainName = "Mumbai Rajdhani Express",
                source = "Mumbai Central",
                sourceCode = "BCT",
                destination = "New Delhi",
                destinationCode = "NDLS",
                totalDistanceKm = 1384,
                stations = listOf(
                    Station(stationName = "Mumbai Central", stationCode = "BCT", distanceKm = 0, scheduledArrival = null, scheduledDeparture = "16:45", actualArrival = "16:45", actualDeparture = "16:45", delayMinutes = 0, day = 1, sequence = 0),
                    Station(stationName = "Vadodara Junction", stationCode = "BRC", distanceKm = 415, scheduledArrival = "22:12", scheduledDeparture = "22:17", actualArrival = "22:12", actualDeparture = "22:17", delayMinutes = 0, day = 1, sequence = 1),
                    Station(stationName = "Surat", stationCode = "ST", distanceKm = 264, scheduledArrival = "20:58", scheduledDeparture = "21:00", actualArrival = "20:58", actualDeparture = "21:00", delayMinutes = 0, day = 1, sequence = 1),
                    Station(stationName = "New Delhi", stationCode = "NDLS", distanceKm = 1384, scheduledArrival = "08:00", scheduledDeparture = null, actualArrival = "08:00", actualDeparture = null, delayMinutes = 0, day = 2, sequence = 3)
                ),
                liveStatus = LiveTrainStatus(
                    trainNumber = "12951",
                    trainName = "Mumbai Rajdhani Express",
                    currentStation = "Surat",
                    currentStationCode = "ST",
                    currentStationSequence = 2,
                    lastStation = "Vadodara Junction",
                    nextStation = "New Delhi",
                    nextStationSequence = 3,
                    isRunning = true,
                    isCancelled = false,
                    delayMinutes = 0,
                    estimatedArrivalNext = "08:00",
                    source = "Mumbai Central",
                    destination = "New Delhi",
                    date = "21 Dec 2026"
                ),
                daysOfWeek = listOf("Daily")
            )
        )

        add(
            TrainRoute(
                trainNumber = "12615",
                trainName = "Tamil Nadu Express",
                source = "New Delhi",
                sourceCode = "NDLS",
                destination = "Chennai Central",
                destinationCode = "MAS",
                totalDistanceKm = 2182,
                stations = listOf(
                    Station(stationName = "New Delhi", stationCode = "NDLS", distanceKm = 0, scheduledArrival = null, scheduledDeparture = "20:00", actualArrival = "20:00", actualDeparture = "20:00", delayMinutes = 0, day = 1, sequence = 0),
                    Station(stationName = "Bhopal Junction", stationCode = "BPL", distanceKm = 700, scheduledArrival = "07:15", scheduledDeparture = "07:20", actualArrival = "07:15", actualDeparture = "07:20", delayMinutes = 0, day = 2, sequence = 1),
                    Station(stationName = "Nagpur Junction", stationCode = "NGP", distanceKm = 1000, scheduledArrival = "11:40", scheduledDeparture = "11:45", actualArrival = "11:50", actualDeparture = "11:55", delayMinutes = 10, day = 2, sequence = 2),
                    Station(stationName = "Vijayawada Junction", stationCode = "BZA", distanceKm = 1450, scheduledArrival = "19:20", scheduledDeparture = "19:25", actualArrival = "19:20", actualDeparture = "19:25", delayMinutes = 0, day = 2, sequence = 3),
                    Station(stationName = "Chennai Central", stationCode = "MAS", distanceKm = 2182, scheduledArrival = "05:30", scheduledDeparture = null, actualArrival = "05:30", actualDeparture = null, delayMinutes = 0, day = 3, sequence = 4)
                ),
                liveStatus = LiveTrainStatus(
                    trainNumber = "12615",
                    trainName = "Tamil Nadu Express",
                    currentStation = "Nagpur Junction",
                    currentStationCode = "NGP",
                    currentStationSequence = 2,
                    lastStation = "Bhopal Junction",
                    nextStation = "Vijayawada Junction",
                    nextStationSequence = 3,
                    isRunning = true,
                    isCancelled = false,
                    delayMinutes = 10,
                    estimatedArrivalNext = "19:30",
                    source = "New Delhi",
                    destination = "Chennai Central",
                    date = "21 Dec 2026"
                ),
                daysOfWeek = listOf("Daily")
            )
        )
    }

    override suspend fun getLiveStatus(trainNumber: String): LiveTrainStatus {
        simulateNetworkDelay()
        return routes.find { it.trainNumber == trainNumber }!!
            .liveStatus!!
    }

    override suspend fun getRoute(trainNumber: String): TrainRoute {
        simulateNetworkDelay()
        return routes.find { it.trainNumber == trainNumber }!!
    }

    override suspend fun searchTrains(
        sourceCode: String,
        destCode: String,
        date: String
    ): List<TrainSearchResult> {
        simulateNetworkDelay()
        return routes
            .filter { it.sourceCode.equals(sourceCode, ignoreCase = true) && it.destinationCode.equals(destCode, ignoreCase = true) }
            .map { r ->
                TrainSearchResult(
                    trainNumber = r.trainNumber,
                    trainName = r.trainName,
                    source = r.source,
                    destination = r.destination,
                    departureTime = r.stations.firstOrNull { it.scheduledArrival == null }?.scheduledDeparture ?: "--",
                    arrivalTime = r.stations.lastOrNull { it.scheduledDeparture == null }?.scheduledArrival ?: "--",
                    travelDuration = "${r.totalDistanceKm} km"
                )
            }
    }

    override fun getLiveStatusFlow(trainNumber: String): Flow<LiveTrainStatus> = flow {
        emit(getLiveStatus(trainNumber))
    }

    private suspend fun simulateNetworkDelay() {
        delay(600 + (Math.random() * 400).toLong())
    }
}
