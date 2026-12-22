package com.example.traintracker.ui.screens

import androidx.compose.foundation.layout.*
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.material3.*
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.runtime.Composable
import androidx.compose.runtime.collectAsState
import androidx.compose.runtime.getValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.unit.dp
import androidx.lifecycle.viewmodel.compose.viewModel
import com.example.traintracker.di.AppContainer
import com.example.traintracker.ui.FavoritesViewModel
import com.example.traintracker.ui.theme.TrainTrackerTheme

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun FavoritesScreen() {
    val viewModel: FavoritesViewModel = viewModel {
        FavoritesViewModel(AppContainer.repository)
    }
    val uiState by viewModel.uiState.collectAsState()

    Scaffold(
        topBar = {
            TopAppBar(
                title = { Text("Favorite Trains") },
                actions = {
                    IconButton(onClick = { viewModel.refresh() }) {
                        Text("↻")
                    }
                }
            )
        }
    ) { padding ->
        Column(
            modifier = Modifier.fillMaxSize().padding(padding).padding(16.dp)
        ) {
            if (uiState.favorites.isEmpty()) {
                Column(
                    modifier = Modifier.fillMaxSize(),
                    horizontalAlignment = Alignment.CenterHorizontally
                ) {
                    Text(text = "🚂", style = MaterialTheme.typography.displayMedium)
                    Spacer(modifier = Modifier.height(12.dp))
                    Text(text = "No favorite trains yet", style = MaterialTheme.typography.bodyMedium)
                    Text(text = "Track a train and add it to favorites", style = MaterialTheme.typography.bodySmall, color = MaterialTheme.colorScheme.onSurfaceVariant)
                }
            } else {
                Text(text = "Your favorite trains", style = MaterialTheme.typography.titleMedium)
                Spacer(modifier = Modifier.height(12.dp))
                LazyColumn(modifier = Modifier.fillMaxSize()) {
                    items<String>(uiState.favorites, key = { it }) { trainNumber ->
                        FavoriteRow(
                            trainNumber = trainNumber,
                            isFavorite = viewModel.isFavorite(trainNumber),
                            onRemove = { viewModel.toggle(trainNumber) }
                        )
                    }
                }
            }
        }
    }
}

@Composable
private fun FavoriteRow(
    trainNumber: String,
    isFavorite: Boolean,
    onRemove: () -> Unit
) {
    Row(
        modifier = Modifier.fillMaxWidth().padding(vertical = 4.dp),
        verticalAlignment = Alignment.CenterVertically
    ) {
        Column {
            Text(text = "Train $trainNumber")
            Text(text = "Tap to view live status", style = MaterialTheme.typography.labelSmall, color = MaterialTheme.colorScheme.onSurfaceVariant)
        }
        Spacer(modifier = Modifier.weight(1f))
        IconButton(onClick = onRemove) {
            Text(text = "🗑️")
        }
    }
}
