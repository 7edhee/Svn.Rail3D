package com.example.traintracker.ui

import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.example.traintracker.domain.SearchTrainsUseCase
import com.example.traintracker.model.TrainSearchResult
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.launch

class TrackSelectionViewModel constructor(
    private val searchTrains: SearchTrainsUseCase
) : ViewModel() {

    private val _uiState = MutableStateFlow(TrackSelectionState())
    val uiState: StateFlow<TrackSelectionState> = _uiState

    var sourceCode: String
        get() = _uiState.value.sourceCode
        set(value) {
            _uiState.value = _uiState.value.copy(sourceCode = value)
        }

    var destCode: String
        get() = _uiState.value.destCode
        set(value) {
            _uiState.value = _uiState.value.copy(destCode = value)
        }

    var date: String
        get() = _uiState.value.date
        set(value) {
            _uiState.value = _uiState.value.copy(date = value)
        }

    fun search() {
        val s = sourceCode.trim()
        val d = destCode.trim()
        if (s.isEmpty() || d.isEmpty()) {
            _uiState.value = _uiState.value.copy(error = "Enter both station codes")
            return
        }
        viewModelScope.launch {
            _uiState.value = _uiState.value.copy(loading = true)
            try {
                val results = searchTrains.execute(s, d, date)
                _uiState.value = _uiState.value.copy(results = results, error = null, loading = false)
            } catch (e: Exception) {
                _uiState.value = _uiState.value.copy(loading = false, error = "Search failed")
            }
        }
    }
}

data class TrackSelectionState(
    var sourceCode: String = "",
    var destCode: String = "",
    var date: String = "",
    var results: List<TrainSearchResult> = emptyList(),
    var loading: Boolean = false,
    var error: String? = null
)
