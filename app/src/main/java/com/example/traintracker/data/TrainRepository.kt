package com.example.traintracker.data

import com.example.traintracker.data.railradar.RailRadarApiService
import com.example.traintracker.data.railradar.SharedPrefsApiKeyStore
import com.example.traintracker.model.LiveTrainStatus
import com.example.traintracker.model.TrainRoute
import com.example.traintracker.model.TrainSearchResult
import kotlinx.coroutines.flow.Flow

interface TrainRepository {
    suspend fun getLiveStatus(trainNumber: String): LiveTrainStatus
    suspend fun getRoute(trainNumber: String): TrainRoute
    suspend fun searchTrains(sourceCode: String, destCode: String, date: String): List<TrainSearchResult>
    fun watchLiveStatus(trainNumber: String): Flow<LiveTrainStatus>
    fun saveRecentSearch(trainNumber: String)
    fun getRecentSearches(): List<String>
    fun saveFavorite(trainNumber: String)
    fun removeFavorite(trainNumber: String)
    fun getFavorites(): List<String>
    fun isFavorite(trainNumber: String): Boolean
    fun hasApiKey(): Boolean
    fun setApiKey(apiKey: String)
    fun getApiKey(): String?
}

@javax.inject.Singleton
class TrainRepositoryImpl @javax.inject.Inject constructor(
    private val railRadarApiService: RailRadarApiService,
    private val apiKeyStore: SharedPrefsApiKeyStore
) : TrainRepository {

    private val mockService = com.example.traintracker.data.MockTrainApiService
    private val _recentSearches = mutableListOf<String>()
    private val _favorites = mutableListOf<String>()

    override suspend fun getLiveStatus(trainNumber: String): LiveTrainStatus {
        if (hasApiKey()) {
            return try {
                railRadarApiService.getLiveStatus(trainNumber)
            } catch (e: Exception) {
                mockService.getLiveStatus(trainNumber)
            }
        }
        return mockService.getLiveStatus(trainNumber)
    }

    override suspend fun getRoute(trainNumber: String): TrainRoute {
        if (hasApiKey()) {
            return try {
                railRadarApiService.getRoute(trainNumber)
            } catch (e: Exception) {
                mockService.getRoute(trainNumber)
            }
        }
        return mockService.getRoute(trainNumber)
    }

    override suspend fun searchTrains(
        sourceCode: String,
        destCode: String,
        date: String
    ): List<TrainSearchResult> {
        if (hasApiKey()) {
            return try {
                railRadarApiService.searchTrains(sourceCode, destCode, date)
            } catch (e: Exception) {
                mockService.searchTrains(sourceCode, destCode, date)
            }
        }
        return mockService.searchTrains(sourceCode, destCode, date)
    }

    override fun watchLiveStatus(trainNumber: String): Flow<LiveTrainStatus> {
        if (hasApiKey()) {
            return railRadarApiService.getLiveStatusFlow(trainNumber)
        }
        return mockService.getLiveStatusFlow(trainNumber)
    }

    override fun saveRecentSearch(trainNumber: String) {
        _recentSearches.remove(trainNumber)
        _recentSearches.add(0, trainNumber)
        if (_recentSearches.size > 20) _recentSearches.removeAt(_recentSearches.size - 1)
    }

    override fun getRecentSearches(): List<String> = _recentSearches.toList()

    override fun saveFavorite(trainNumber: String) {
        if (!_favorites.contains(trainNumber)) _favorites.add(trainNumber)
    }

    override fun removeFavorite(trainNumber: String) {
        _favorites.remove(trainNumber)
    }

    override fun getFavorites(): List<String> = _favorites.toList()

    override fun isFavorite(trainNumber: String): Boolean = _favorites.contains(trainNumber)

    override fun hasApiKey(): Boolean = apiKeyStore.getApiKey() != null

    override fun setApiKey(apiKey: String) = apiKeyStore.saveApiKey(apiKey)

    override fun getApiKey(): String? = apiKeyStore.getApiKey()
}
