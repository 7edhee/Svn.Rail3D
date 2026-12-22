package com.example.traintracker.ui

import androidx.compose.foundation.layout.*
import androidx.compose.material3.*
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.runtime.Composable
import androidx.compose.runtime.collectAsState
import androidx.compose.runtime.getValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.lifecycle.viewmodel.compose.viewModel
import com.example.traintracker.di.AppContainer
import com.example.traintracker.model.LiveTrainStatus
import com.example.traintracker.model.TrainRoute
import com.example.traintracker.ui.theme.TrainTrackerTheme

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun LiveTrackingScreen() {
    val viewModel: LiveTrackingViewModel = viewModel {
        LiveTrackingViewModel(AppContainer.getLiveStatus, AppContainer.getRoute)
    }
    val uiState by viewModel.uiState.collectAsState()

    Scaffold(
        topBar = {
            TopAppBar(
                title = { Text("Live Train Status") },
                actions = {
                    IconButton(onClick = { viewModel.loadLiveStatus() }) {
                        Text("↻")
                    }
                }
            )
        },
        floatingActionButton = {
            ExtendedFloatingActionButton(
                onClick = { viewModel.loadLiveStatus() },
                icon = { Text("🔍") },
                text = { Text("Track") }
            )
        }
    ) { padding ->
        Column(
            modifier = Modifier.fillMaxSize().padding(padding).padding(16.dp)
        ) {
            TextField(
                value = viewModel.trainNumber,
                onValueChange = { viewModel.trainNumber = it },
                label = { Text("Train Number (e.g. 12301)") },
                singleLine = true,
                modifier = Modifier.fillMaxWidth(),
                trailingIcon = {
                    IconButton(onClick = { viewModel.loadLiveStatus() }) {
                        Text("🔍")
                    }
                }
            )

            Spacer(modifier = Modifier.height(16.dp))

            if (uiState.loading) {
                CircularProgressIndicator(modifier = Modifier.align(Alignment.CenterHorizontally))
            }

            uiState.error?.let { error ->
                Text(text = error, color = MaterialTheme.colorScheme.error, modifier = Modifier.padding(top = 8.dp))
            }

            uiState.liveStatus?.let { status ->
                LiveStatusCard(status = status)
                Spacer(modifier = Modifier.height(16.dp))

                Row(
                    modifier = Modifier.fillMaxWidth(),
                    horizontalArrangement = Arrangement.SpaceBetween
                ) {
                    Button(onClick = { viewModel.loadRoute() }) {
                        Text(text = "View Route")
                    }
                    Button(
                        onClick = { viewModel.toggleFavorite() },
                        colors = ButtonDefaults.buttonColors(
                            containerColor = if (uiState.isFavorite) MaterialTheme.colorScheme.secondaryContainer else MaterialTheme.colorScheme.surface
                        )
                    ) {
                        Text(text = if (uiState.isFavorite) "★" else "☆")
                    }
                }

                uiState.trainRoute?.let { route ->
                    Spacer(modifier = Modifier.height(16.dp))
                    TrainRouteSummary(route = route)
                }
            }
        }
    }
}

@Composable
private fun LiveStatusCard(status: LiveTrainStatus) {
    Card(
        modifier = Modifier.fillMaxWidth(),
        elevation = CardDefaults.cardElevation(defaultElevation = 2.dp)
    ) {
        Column(modifier = Modifier.padding(16.dp)) {
            Row(
                modifier = Modifier.fillMaxWidth(),
                horizontalArrangement = Arrangement.SpaceBetween
            ) {
                Text(
                    text = "${status.trainNumber} • ${status.trainName}",
                    style = MaterialTheme.typography.titleLarge,
                    fontWeight = FontWeight.Bold
                )
                Text(
                    text = when {
                        status.isCancelled -> "Cancelled"
                        status.delayMinutes > 0 -> "Delayed ${status.delayMinutes} min"
                        else -> "On time"
                    },
                    style = MaterialTheme.typography.labelSmall,
                    color = when {
                        status.isCancelled -> MaterialTheme.colorScheme.error
                        status.delayMinutes > 0 -> Color(0xFFB8860B)
                        else -> Color(0xFF1E7E34)
                    }
                )
            }
            Spacer(modifier = Modifier.height(12.dp))

            Row(
                modifier = Modifier.fillMaxWidth(),
                horizontalArrangement = Arrangement.SpaceBetween
            ) {
                Column {
                    Text(text = "Current Station", style = MaterialTheme.typography.bodySmall, color = MaterialTheme.colorScheme.onSurfaceVariant)
                    Text(text = status.currentStation, style = MaterialTheme.typography.titleMedium)
                    Text(text = status.currentStationCode, style = MaterialTheme.typography.labelSmall, color = MaterialTheme.colorScheme.onSurfaceVariant)
                }
                Column {
                    Text(text = "Last Station", style = MaterialTheme.typography.bodySmall, color = MaterialTheme.colorScheme.onSurfaceVariant)
                    Text(text = status.lastStation ?: "—", style = MaterialTheme.typography.titleMedium)
                }
                Column {
                    Text(text = "Next Station", style = MaterialTheme.typography.bodySmall, color = MaterialTheme.colorScheme.onSurfaceVariant)
                    Text(text = status.nextStation ?: "—", style = MaterialTheme.typography.titleMedium)
                }
            }
            Spacer(modifier = Modifier.height(12.dp))

            Row(
                modifier = Modifier.fillMaxWidth(),
                horizontalArrangement = Arrangement.SpaceBetween
            ) {
                Column {
                    Text(text = "📅 Date", style = MaterialTheme.typography.bodyMedium)
                    Text(text = status.date, style = MaterialTheme.typography.labelSmall, color = MaterialTheme.colorScheme.onSurfaceVariant)
                }
                Column {
                    Text(text = "🚂 Status", style = MaterialTheme.typography.bodyMedium)
                    Text(
                        text = if (status.isCancelled) "Cancelled" else (if (status.isRunning) "Running" else "Stopped"),
                        style = MaterialTheme.typography.labelSmall,
                        color = MaterialTheme.colorScheme.onSurfaceVariant
                    )
                }
            }
        }
    }
}

@Composable
private fun TrainRouteSummary(route: TrainRoute) {
    Card(
        modifier = Modifier.fillMaxWidth(),
        elevation = CardDefaults.cardElevation(defaultElevation = 1.dp)
    ) {
        Column(modifier = Modifier.padding(16.dp)) {
            Text(text = "Route Overview", style = MaterialTheme.typography.titleMedium, modifier = Modifier.padding(bottom = 8.dp))
            Row(
                modifier = Modifier.fillMaxWidth(),
                horizontalArrangement = Arrangement.SpaceBetween
            ) {
                Column {
                    Text(text = "Source", style = MaterialTheme.typography.labelSmall, color = MaterialTheme.colorScheme.onSurfaceVariant)
                    Text(text = route.source, style = MaterialTheme.typography.bodyMedium, fontWeight = FontWeight.Bold)
                    Text(text = route.sourceCode, style = MaterialTheme.typography.labelSmall, color = MaterialTheme.colorScheme.onSurfaceVariant)
                }
                Text(text = "→", style = MaterialTheme.typography.titleLarge)
                Column {
                    Text(text = "Destination", style = MaterialTheme.typography.labelSmall, color = MaterialTheme.colorScheme.onSurfaceVariant)
                    Text(text = route.destination, style = MaterialTheme.typography.bodyMedium, fontWeight = FontWeight.Bold)
                    Text(text = route.destinationCode, style = MaterialTheme.typography.labelSmall, color = MaterialTheme.colorScheme.onSurfaceVariant)
                }
            }
            Spacer(modifier = Modifier.height(8.dp))
            Text(text = "Total: ${route.totalDistanceKm} km • ${route.stations.size} stations", style = MaterialTheme.typography.bodySmall, color = MaterialTheme.colorScheme.onSurfaceVariant)
        }
    }
}
