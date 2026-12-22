package com.example.traintracker.domain

import com.example.traintracker.data.TrainRepository
import com.example.traintracker.model.LiveTrainStatus
import kotlinx.coroutines.flow.Flow
import javax.inject.Inject

class GetLiveTrainStatusUseCase @Inject constructor(
    private val repository: TrainRepository
) {
    suspend fun execute(trainNumber: String): LiveTrainStatus =
        repository.getLiveStatus(trainNumber)

    fun watch(trainNumber: String): Flow<LiveTrainStatus> =
        repository.watchLiveStatus(trainNumber)
}

class GetTrainRouteUseCase @Inject constructor(
    private val repository: TrainRepository
) {
    suspend fun execute(trainNumber: String): com.example.traintracker.model.TrainRoute =
        repository.getRoute(trainNumber)
}

class SearchTrainsUseCase @Inject constructor(
    private val repository: TrainRepository
) {
    suspend fun execute(sourceCode: String, destCode: String, date: String): List<com.example.traintracker.model.TrainSearchResult> =
        repository.searchTrains(sourceCode, destCode, date)
}
