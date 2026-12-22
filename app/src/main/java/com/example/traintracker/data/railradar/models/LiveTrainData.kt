package com.example.traintracker.data.railradar.models

import com.google.gson.annotations.SerializedName

data class LiveTrainData(
    @SerializedName("trainNumber") val trainNumber: String?,
    @SerializedName("trainName") val trainName: String?,
    @SerializedName("status") val status: String?,
    @SerializedName("delayMinutes") val delayMinutes: Int?,
    @SerializedName("currentStation") val currentStation: String?,
    @SerializedName("currentStationCode") val currentStationCode: String?,
    @SerializedName("currentStationSequence") val currentStationSequence: Int?,
    @SerializedName("lastStation") val lastStation: String?,
    @SerializedName("nextStation") val nextStation: String?,
    @SerializedName("nextStationSequence") val nextStationSequence: Int?,
    @SerializedName("isRunning") val isRunning: Boolean?,
    @SerializedName("isCancelled") val isCancelled: Boolean?,
    @SerializedName("estimatedArrivalNext") val estimatedArrivalNext: String?,
    @SerializedName("source") val source: String?,
    @SerializedName("destination") val destination: String?,
    @SerializedName("date") val date: String?,
    @SerializedName("updatedAt") val updatedAt: Long?
)
