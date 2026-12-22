package com.example.traintracker.data.railradar

import com.example.traintracker.data.railradar.models.*
import retrofit2.http.GET
import retrofit2.http.Header
import retrofit2.http.Path

interface RailRadarService {

    @GET("trains/{number}/live")
    suspend fun getLiveTrainStatus(
        @Header("Authorization") apiKey: String,
        @Path("number") trainNumber: String
    ): ApiResponse<LiveTrainData>

    @GET("trains/{number}/route")
    suspend fun getTrainRoute(
        @Header("Authorization") apiKey: String,
        @Path("number") trainNumber: String
    ): ApiResponse<TrainRouteData>

    @GET("trains/between/{from}/{to}")
    suspend fun getTrainsBetweenStations(
        @Header("Authorization") apiKey: String,
        @Path("from") sourceCode: String,
        @Path("to") destCode: String
    ): ApiResponse<List<TrainSearchData>>
}
