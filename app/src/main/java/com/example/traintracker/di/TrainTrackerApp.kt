package com.example.traintracker.di

import android.app.Application

class TrainTrackerApp : Application() {
    override fun onCreate() {
        super.onCreate()
        AppContainer.init(applicationContext)
    }
}
