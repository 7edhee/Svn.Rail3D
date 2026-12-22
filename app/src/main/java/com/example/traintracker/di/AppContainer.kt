package com.example.traintracker.di

import android.content.Context
import com.example.traintracker.data.MockTrainApiService
import com.example.traintracker.data.TrainApiService
import com.example.traintracker.data.TrainRepository
import com.example.traintracker.data.TrainRepositoryImpl
import com.example.traintracker.data.railradar.RailRadarApiService
import com.example.traintracker.data.railradar.SharedPrefsApiKeyStore
import com.example.traintracker.domain.GetLiveTrainStatusUseCase
import com.example.traintracker.domain.GetTrainRouteUseCase
import com.example.traintracker.domain.SearchTrainsUseCase

object AppContainer {
    private var appContext: Context? = null
    private var keyStore: SharedPrefsApiKeyStore? = null
    private var radarService: RailRadarApiService? = null
    private var repo: TrainRepository? = null

    fun init(ctx: Context) {
        appContext = ctx.applicationContext
        keyStore = SharedPrefsApiKeyStore(appContext!!)
        radarService = RailRadarApiService(keyStore!!.getApiKey())
        repo = TrainRepositoryImpl(radarService!!, keyStore!!)
    }

    val apiKeyStore: SharedPrefsApiKeyStore
        get() = checkNotNull(keyStore) { "AppContainer not initialized" }

    val repository: TrainRepository
        get() = checkNotNull(repo) { "AppContainer not initialized" }

    val getLiveStatus: GetLiveTrainStatusUseCase
        get() = GetLiveTrainStatusUseCase(this.repository)

    val getRoute: GetTrainRouteUseCase
        get() = GetTrainRouteUseCase(this.repository)

    val searchTrains: SearchTrainsUseCase
        get() = SearchTrainsUseCase(this.repository)

    fun setApiKey(apiKey: String) {
        keyStore?.saveApiKey(apiKey)
        radarService = RailRadarApiService(apiKey)
        repo = TrainRepositoryImpl(radarService!!, keyStore!!)
    }
}
