package com.example.traintracker.data

interface ApiKeyStore {
    fun getApiKey(): String?
    fun saveApiKey(apiKey: String)
}
