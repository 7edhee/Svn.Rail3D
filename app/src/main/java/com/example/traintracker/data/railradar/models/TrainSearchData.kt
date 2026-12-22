package com.example.traintracker.data.railradar.models

import com.google.gson.annotations.SerializedName

data class TrainSearchData(
    @SerializedName("trainNumber") val trainNumber: String?,
    @SerializedName("trainName") val trainName: String?,
    @SerializedName("source") val source: String?,
    @SerializedName("destination") val destination: String?,
    @SerializedName("sourceCode") val sourceCode: String?,
    @SerializedName("destinationCode") val destinationCode: String?,
    @SerializedName("departureTime") val departureTime: String?,
    @SerializedName("arrivalTime") val arrivalTime: String?,
    @SerializedName("travelDuration") val travelDuration: String?,
    @SerializedName("availableClasses") val availableClasses: List<String>?
)
