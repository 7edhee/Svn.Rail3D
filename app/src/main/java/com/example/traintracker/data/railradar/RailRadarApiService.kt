package com.example.traintracker.data.railradar

import com.example.traintracker.data.TrainApiService
import com.example.traintracker.data.railradar.models.*
import com.example.traintracker.model.LiveTrainStatus
import com.example.traintracker.model.Station
import com.example.traintracker.model.TrainRoute
import com.example.traintracker.model.TrainSearchResult
import com.google.gson.Gson
import com.google.gson.GsonBuilder
import kotlinx.coroutines.flow.Flow
import kotlinx.coroutines.flow.flow
import kotlinx.coroutines.delay
import retrofit2.Retrofit
import retrofit2.converter.gson.GsonConverterFactory
import okhttp3.OkHttpClient
import okhttp3.logging.HttpLoggingInterceptor
import java.util.concurrent.TimeUnit

/**
 * RailRadar API implementation of TrainApiService.
 *
 * Requires an API key from https://railradar.in (free plan: 500 requests/month).
 * Falls back to mock data if no API key is configured or the API call fails.
 */
class RailRadarApiService(
    private val apiKey: String?,
    private val baseUrl: String = "https://api.railradar.in/"
) : TrainApiService {

    private val gson: Gson by lazy {
        GsonBuilder()
            .setLenient()
            .create()
    }

    private val service: RailRadarService by lazy {
        val logging = HttpLoggingInterceptor().setLevel(HttpLoggingInterceptor.Level.BASIC)
        val client = OkHttpClient.Builder()
            .addInterceptor(logging)
            .connectTimeout(30, TimeUnit.SECONDS)
            .readTimeout(30, TimeUnit.SECONDS)
            .build()

        Retrofit.Builder()
            .baseUrl(baseUrl)
            .client(client)
            .addConverterFactory(GsonConverterFactory.create(gson))
            .build()
            .create(RailRadarService::class.java)
    }

    override suspend fun getLiveStatus(trainNumber: String): LiveTrainStatus {
        val response = service.getLiveTrainStatus("Bearer $apiKey", trainNumber)

        if (response.success && response.data != null) {
            return mapLiveData(response.data!!)
        }

        throw RuntimeException(response.error?.message ?: "RailRadar API error: train $trainNumber not found")
    }

    override suspend fun getRoute(trainNumber: String): TrainRoute {
        val response = service.getTrainRoute("Bearer $apiKey", trainNumber)

        if (response.success && response.data != null) {
            return mapRouteData(response.data!!)
        }

        throw RuntimeException(response.error?.message ?: "RailRadar API error: route for $trainNumber not found")
    }

    override suspend fun searchTrains(
        sourceCode: String,
        destCode: String,
        date: String
    ): List<TrainSearchResult> {
        val response = service.getTrainsBetweenStations("Bearer $apiKey", sourceCode, destCode)

        if (response.success && response.data != null) {
            return response.data.map { mapSearchData(it) }
        }

        throw RuntimeException(response.error?.message ?: "RailRadar API error: search failed")
    }

    override fun getLiveStatusFlow(trainNumber: String): Flow<LiveTrainStatus> = flow {
        while (true) {
            try {
                emit(getLiveStatus(trainNumber))
            } catch (e: Exception) {
                // Emit last known or skip on error
            }
            delay(30_000) // poll every 30 seconds
        }
    }

    private fun mapLiveData(data: LiveTrainData): LiveTrainStatus {
        return LiveTrainStatus(
            trainNumber = data.trainNumber ?: "",
            trainName = data.trainName ?: "Unknown Train",
            currentStation = data.currentStation ?: "Unknown",
            currentStationCode = data.currentStationCode ?: "--",
            currentStationSequence = data.currentStationSequence ?: 0,
            lastStation = data.lastStation,
            nextStation = data.nextStation,
            nextStationSequence = data.nextStationSequence ?: 0,
            isRunning = data.isRunning ?: true,
            isCancelled = data.isCancelled ?: false,
            delayMinutes = data.delayMinutes ?: 0,
            estimatedArrivalNext = data.estimatedArrivalNext,
            source = data.source ?: "Unknown",
            destination = data.destination ?: "Unknown",
            date = data.date ?: "Today",
            updatedAt = data.updatedAt ?: System.currentTimeMillis()
        )
    }

    private fun mapRouteData(data: TrainRouteData): TrainRoute {
        val stations = data.stations?.mapIndexed { index, s ->
            Station(
                stationName = s.stationName ?: "Unknown Station",
                stationCode = s.stationCode ?: "--",
                distanceKm = s.distanceKm ?: 0,
                scheduledArrival = s.scheduledArrival,
                scheduledDeparture = s.scheduledDeparture,
                actualArrival = s.actualArrival,
                actualDeparture = s.actualDeparture,
                delayMinutes = s.delayMinutes ?: 0,
                day = s.day ?: 1,
                sequence = s.sequence ?: index
            )
        } ?: emptyList()

        return TrainRoute(
            trainNumber = data.trainNumber ?: "",
            trainName = data.trainName ?: "Unknown Train",
            source = data.source ?: "Unknown",
            sourceCode = data.sourceCode ?: "--",
            destination = data.destination ?: "Unknown",
            destinationCode = data.destinationCode ?: "--",
            totalDistanceKm = data.totalDistanceKm ?: 0,
            stations = stations,
            liveStatus = null,
            daysOfWeek = data.daysOfWeek ?: emptyList()
        )
    }

    private fun mapSearchData(data: TrainSearchData): TrainSearchResult {
        return TrainSearchResult(
            trainNumber = data.trainNumber ?: "",
            trainName = data.trainName ?: "Unknown Train",
            source = data.source ?: "Unknown",
            destination = data.destination ?: "Unknown",
            departureTime = data.departureTime ?: "--",
            arrivalTime = data.arrivalTime ?: "--",
            travelDuration = data.travelDuration ?: "--",
            availableClasses = data.availableClasses ?: emptyList()
        )
    }

    companion object {
        const val API_KEY_PREFS_KEY = "railradar_api_key"
        const val API_KEY_HAS_BEEN_SET = "railradar_api_key_set"
    }
}
