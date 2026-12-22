package com.example.traintracker.ui.screens

import androidx.compose.foundation.layout.*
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
import com.example.traintracker.ui.LiveTrackingViewModel
import com.example.traintracker.ui.theme.TrainTrackerTheme

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun RouteListScreen() {
    val viewModel: LiveTrackingViewModel = viewModel {
        LiveTrackingViewModel(AppContainer.getLiveStatus, AppContainer.getRoute)
    }
    val uiState by viewModel.uiState.collectAsState()

    Scaffold(
        topBar = {
            TopAppBar(
                title = { Text("Train Route") },
                actions = {
                    IconButton(onClick = { viewModel.loadRoute() }) {
                        Text("↻")
                    }
                }
            )
        }
    ) { padding ->
        Column(
            modifier = Modifier.fillMaxSize().padding(padding).padding(16.dp)
        ) {
            TextField(
                value = viewModel.trainNumber,
                onValueChange = { viewModel.trainNumber = it },
                label = { Text("Train Number") },
                singleLine = true,
                modifier = Modifier.fillMaxWidth()
            )
            Spacer(modifier = Modifier.height(16.dp))

            uiState.error?.let { error ->
                Text(text = error, color = MaterialTheme.colorScheme.error)
                Spacer(modifier = Modifier.height(8.dp))
            }

            if (uiState.loading) {
                CircularProgressIndicator(modifier = Modifier.align(Alignment.CenterHorizontally))
            }

            if (uiState.trainRoute != null) {
                val route = uiState.trainRoute!!
                Column(
                    modifier = Modifier.fillMaxWidth()
                ) {
                    Text(text = "${route.trainNumber} ${route.trainName}", style = MaterialTheme.typography.titleLarge)
                    Spacer(modifier = Modifier.height(8.dp))
                    Text(text = "${route.source} → ${route.destination}", style = MaterialTheme.typography.bodyMedium)
                    Text(text = "${route.totalDistanceKm} km • ${route.stations.size} stations", style = MaterialTheme.typography.bodySmall)
                }
                Spacer(modifier = Modifier.height(16.dp))
                Text(text = "Stations", style = MaterialTheme.typography.titleMedium)
                Spacer(modifier = Modifier.height(8.dp))
                Column(modifier = Modifier.fillMaxWidth()) {
                    for (station in route.stations) {
                        StationListRow(station = station)
                    }
                }
            } else {
                Text(text = "Enter a train number", style = MaterialTheme.typography.bodyMedium)
            }
        }
    }
}

@Composable
private fun StationListRow(station: com.example.traintracker.model.Station) {
    Row(
        modifier = Modifier.fillMaxWidth().padding(vertical = 8.dp),
        verticalAlignment = Alignment.CenterVertically
    ) {
        Column {
            Text(text = station.stationName)
            Text(text = "${station.stationCode} • ${station.distanceKm} km", style = MaterialTheme.typography.labelSmall, color = MaterialTheme.colorScheme.onSurfaceVariant)
        }
        Spacer(modifier = Modifier.weight(1f))
        Column {
            Text(text = station.actualArrival ?: station.scheduledArrival ?: "—")
            Text(text = station.actualDeparture ?: station.scheduledDeparture ?: "—", style = MaterialTheme.typography.labelSmall, color = MaterialTheme.colorScheme.onSurfaceVariant)
        }
    }
}
