package com.example.traintracker.data.railradar

import android.content.Context
import android.content.SharedPreferences
import com.example.traintracker.data.ApiKeyStore
import javax.inject.Inject
import javax.inject.Singleton

@Singleton
class SharedPrefsApiKeyStore @Inject constructor(
    private val context: Context
) : ApiKeyStore {

    private val prefs: SharedPreferences by lazy {
        context.getSharedPreferences("train_tracker_prefs", Context.MODE_PRIVATE)
    }

    override fun getApiKey(): String? {
        return prefs.getString(RailRadarApiService.API_KEY_PREFS_KEY, null)
    }

    override fun saveApiKey(apiKey: String) {
        prefs.edit()
            .putString(RailRadarApiService.API_KEY_PREFS_KEY, apiKey)
            .putBoolean(RailRadarApiService.API_KEY_HAS_BEEN_SET, true)
            .apply()
    }

    fun clearApiKey() {
        prefs.edit()
            .remove(RailRadarApiService.API_KEY_PREFS_KEY)
            .remove(RailRadarApiService.API_KEY_HAS_BEEN_SET)
            .apply()
    }
}
