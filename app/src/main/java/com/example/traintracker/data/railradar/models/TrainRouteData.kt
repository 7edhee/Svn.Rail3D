package com.example.traintracker.data.railradar.models

import com.google.gson.annotations.SerializedName

data class TrainRouteData(
    @SerializedName("trainNumber") val trainNumber: String?,
    @SerializedName("trainName") val trainName: String?,
    @SerializedName("source") val source: String?,
    @SerializedName("sourceCode") val sourceCode: String?,
    @SerializedName("destination") val destination: String?,
    @SerializedName("destinationCode") val destinationCode: String?,
    @SerializedName("totalDistanceKm") val totalDistanceKm: Int?,
    @SerializedName("daysOfWeek") val daysOfWeek: List<String>?,
    @SerializedName("stations") val stations: List<RouteStationData>?
)

data class RouteStationData(
    @SerializedName("stationName") val stationName: String?,
    @SerializedName("stationCode") val stationCode: String?,
    @SerializedName("distanceKm") val distanceKm: Int?,
    @SerializedName("scheduledArrival") val scheduledArrival: String?,
    @SerializedName("scheduledDeparture") val scheduledDeparture: String?,
    @SerializedName("actualArrival") val actualArrival: String?,
    @SerializedName("actualDeparture") val actualDeparture: String?,
    @SerializedName("delayMinutes") val delayMinutes: Int?,
    @SerializedName("day") val day: Int?,
    @SerializedName("sequence") val sequence: Int?
)
