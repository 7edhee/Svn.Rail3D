package com.example.traintracker.data.railradar.models

import com.google.gson.annotations.SerializedName

data class ApiResponse<T>(
    @SerializedName("success") val success: Boolean,
    @SerializedName("data") val data: T?,
    @SerializedName("meta") val meta: ApiMeta?,
    @SerializedName("error") val error: ApiError?
)

data class ApiMeta(
    @SerializedName("traceId") val traceId: String?,
    @SerializedName("timestamp") val timestamp: String?,
    @SerializedName("executionTime") val executionTime: Int?,
    @SerializedName("source") val source: String?
)

data class ApiError(
    @SerializedName("code") val code: String?,
    @SerializedName("message") val message: String?
)
