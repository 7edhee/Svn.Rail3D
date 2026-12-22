package com.example.traintracker.ui

import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.example.traintracker.domain.GetLiveTrainStatusUseCase
import com.example.traintracker.domain.GetTrainRouteUseCase
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.launch

class LiveTrackingViewModel constructor(
    private val getLiveStatus: GetLiveTrainStatusUseCase,
    private val getRoute: GetTrainRouteUseCase
) : ViewModel() {

    private val _uiState = MutableStateFlow(LiveTrackingState())
    val uiState: StateFlow<LiveTrackingState> = _uiState

    var trainNumber: String
        get() = _uiState.value.trainNumber
        set(value) {
            _uiState.value = _uiState.value.copy(trainNumber = value, error = null)
        }

    fun loadLiveStatus() {
        val number = trainNumber.trim()
        if (!number.isValidTrainNumber()) {
            _uiState.value = _uiState.value.copy(error = "Please enter a valid 5-digit train number")
            return
        }
        viewModelScope.launch {
            _uiState.value = _uiState.value.copy(loading = true)
            try {
                val status = getLiveStatus.execute(number)
                _uiState.value = _uiState.value.copy(liveStatus = status, error = null, loading = false)
            } catch (e: Exception) {
                _uiState.value = _uiState.value.copy(loading = false, error = when {
                    e.message?.contains("not found") == true -> "Train not found. Please check the train number."
                    else -> "Unable to connect. Please check your internet."
                })
            }
        }
    }

    fun loadRoute() {
        val number = trainNumber.trim()
        if (!number.isValidTrainNumber()) return
        viewModelScope.launch {
            _uiState.value = _uiState.value.copy(loading = true)
            try {
                val route = getRoute.execute(number)
                _uiState.value = _uiState.value.copy(trainRoute = route, error = null, loading = false)
            } catch (e: Exception) {
                _uiState.value = _uiState.value.copy(loading = false, error = when {
                    e.message?.contains("not found") == true -> "Train not found. Please check the train number."
                    else -> "Unable to connect. Please check your internet."
                })
            }
        }
    }

    fun toggleFavorite() {
        val number = trainNumber.trim()
        if (number.isNotEmpty()) {
            _uiState.value = _uiState.value.copy(isFavorite = !_uiState.value.isFavorite)
        }
    }

    private fun String.isValidTrainNumber(): Boolean =
        length == 5 && all { it.isDigit() }
}

data class LiveTrackingState(
    var trainNumber: String = "",
    var liveStatus: com.example.traintracker.model.LiveTrainStatus? = null,
    var trainRoute: com.example.traintracker.model.TrainRoute? = null,
    var loading: Boolean = false,
    var error: String? = null,
    var isFavorite: Boolean = false
)
