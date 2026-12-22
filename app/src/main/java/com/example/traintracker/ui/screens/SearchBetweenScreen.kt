package com.example.traintracker.ui.screens

import androidx.compose.foundation.layout.*
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.material3.*
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.runtime.Composable
import androidx.compose.runtime.collectAsState
import androidx.compose.runtime.getValue
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.unit.dp
import androidx.lifecycle.viewmodel.compose.viewModel
import com.example.traintracker.di.AppContainer
import com.example.traintracker.ui.TrackSelectionViewModel
import com.example.traintracker.ui.theme.TrainTrackerTheme

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun SearchBetweenScreen() {
    val viewModel: TrackSelectionViewModel = viewModel {
        TrackSelectionViewModel(AppContainer.searchTrains)
    }
    val uiState by viewModel.uiState.collectAsState()

    Scaffold(
        topBar = {
            TopAppBar(title = { Text("Trains Between Stations") })
        }
    ) { padding ->
        Column(
            modifier = Modifier.fillMaxSize().padding(padding).padding(16.dp)
        ) {
            TextField(
                value = viewModel.sourceCode,
                onValueChange = { viewModel.sourceCode = it },
                label = { Text("Source Station Code (e.g. HWH)") },
                singleLine = true,
                modifier = Modifier.fillMaxWidth()
            )
            Spacer(modifier = Modifier.height(12.dp))
            TextField(
                value = viewModel.destCode,
                onValueChange = { viewModel.destCode = it },
                label = { Text("Destination Station Code (e.g. NDLS)") },
                singleLine = true,
                modifier = Modifier.fillMaxWidth()
            )
            Spacer(modifier = Modifier.height(12.dp))
            TextField(
                value = viewModel.date,
                onValueChange = { viewModel.date = it },
                label = { Text("Date (e.g. 21 Dec 2026)") },
                singleLine = true,
                modifier = Modifier.fillMaxWidth()
            )
            Spacer(modifier = Modifier.height(20.dp))

            Button(
                onClick = { viewModel.search() },
                modifier = Modifier.fillMaxWidth()
            ) {
                if (uiState.loading) {
                    CircularProgressIndicator(modifier = Modifier.size(20.dp))
                } else {
                    Text(text = "Search Trains")
                }
            }

            uiState.error?.let { error ->
                Spacer(modifier = Modifier.height(12.dp))
                Text(text = error, color = MaterialTheme.colorScheme.error)
            }

            if (uiState.results.isNotEmpty()) {
                Spacer(modifier = Modifier.height(16.dp))
                Text(text = "Results", style = MaterialTheme.typography.titleMedium)
                Spacer(modifier = Modifier.height(8.dp))
                LazyColumn(
                    modifier = Modifier.fillMaxSize()
                ) {
                    items(uiState.results) { train ->
                        SearchResultRow(train = train)
                    }
                }
            }
        }
    }
}

@Composable
private fun SearchResultRow(train: com.example.traintracker.model.TrainSearchResult) {
    Card(
        modifier = Modifier.fillMaxWidth().padding(bottom = 8.dp),
        elevation = CardDefaults.cardElevation(defaultElevation = 1.dp)
    ) {
        Row(
            modifier = Modifier.padding(12.dp),
            verticalAlignment = Alignment.CenterVertically
        ) {
            Column {
                Text(text = "${train.trainNumber} ${train.trainName}")
                Text(text = "${train.source} → ${train.destination}", style = MaterialTheme.typography.labelSmall, color = MaterialTheme.colorScheme.onSurfaceVariant)
            }
            Spacer(modifier = Modifier.weight(1f))
            Column {
                Text(text = train.departureTime)
                Text(text = train.arrivalTime, style = MaterialTheme.typography.labelSmall, color = MaterialTheme.colorScheme.onSurfaceVariant)
                Text(text = train.travelDuration, style = MaterialTheme.typography.labelSmall, color = MaterialTheme.colorScheme.onSurfaceVariant)
            }
        }
    }
}
