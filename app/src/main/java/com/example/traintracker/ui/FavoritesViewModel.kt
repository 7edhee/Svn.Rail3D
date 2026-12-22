package com.example.traintracker.ui

import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.example.traintracker.data.TrainRepository
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.launch

class FavoritesViewModel constructor(
    private val repository: TrainRepository
) : ViewModel() {

    private val _uiState = MutableStateFlow(FavoritesState())
    val uiState: StateFlow<FavoritesState> = _uiState

    init {
        refresh()
    }

    fun refresh() {
        viewModelScope.launch {
            _uiState.value = _uiState.value.copy(favorites = repository.getFavorites())
        }
    }

    fun toggle(trainNumber: String) {
        if (repository.isFavorite(trainNumber)) {
            repository.removeFavorite(trainNumber)
        } else {
            repository.saveFavorite(trainNumber)
        }
        refresh()
    }

    fun isFavorite(trainNumber: String): Boolean = repository.isFavorite(trainNumber)
}

data class FavoritesState(
    var favorites: List<String> = emptyList()
)
