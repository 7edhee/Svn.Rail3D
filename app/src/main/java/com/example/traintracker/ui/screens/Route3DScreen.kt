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
import com.example.traintracker.ui.components.TrackCanvas3D
import com.example.traintracker.ui.theme.TrainTrackerTheme

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun Route3DScreen() {
    val viewModel: LiveTrackingViewModel = viewModel {
        LiveTrackingViewModel(AppContainer.getLiveStatus, AppContainer.getRoute)
    }
    val uiState by viewModel.uiState.collectAsState()

    Scaffold(
        topBar = {
            TopAppBar(
                title = { Text("3D Track View") },
                actions = {
                    IconButton(onClick = { /* refresh */ }) {
                        Text("↻")
                    }
                }
            )
        }
    ) { padding ->
        Column(
            modifier = Modifier.fillMaxSize().padding(padding).padding(12.dp)
        ) {
            TextField(
                value = viewModel.trainNumber,
                onValueChange = { viewModel.trainNumber = it },
                label = { Text("Train Number") },
                singleLine = true,
                modifier = Modifier.fillMaxWidth(),
                trailingIcon = {
                    IconButton(onClick = { viewModel.loadRoute() }) {
                        Text("🔍")
                    }
                }
            )
            Spacer(modifier = Modifier.height(12.dp))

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
                    Text(text = "${route.trainNumber} ${route.trainName}", style = MaterialTheme.typography.titleMedium)
                    uiState.liveStatus?.let { status ->
                        Text(text = "At: ${status.currentStation}", style = MaterialTheme.typography.bodyMedium, color = MaterialTheme.colorScheme.primary)
                    }
                }
                Spacer(modifier = Modifier.height(12.dp))

                TrackCanvas3D(stations = route.stations, liveStatus = uiState.liveStatus)

                Spacer(modifier = Modifier.height(12.dp))
                Text(text = "Stations", style = MaterialTheme.typography.titleMedium)
                Spacer(modifier = Modifier.height(8.dp))
                Column(modifier = Modifier.fillMaxWidth()) {
                    for (station in route.stations) {
                        StationRow3D(station = station, isCurrent = station.sequence == uiState.liveStatus?.currentStationSequence)
                    }
                }
            } else {
                Text(text = "Enter a train number", style = MaterialTheme.typography.bodyMedium)
            }
        }
    }
}

@Composable
private fun StationRow3D(
    station: com.example.traintracker.model.Station,
    isCurrent: Boolean
) {
    Row(
        modifier = Modifier.fillMaxWidth().padding(vertical = 4.dp, horizontal = 8.dp),
        verticalAlignment = Alignment.CenterVertically
    ) {
        Column {
            Text(text = station.stationName, color = if (isCurrent) MaterialTheme.colorScheme.primary else MaterialTheme.colorScheme.onSurface)
            Text(text = "${station.stationCode} • ${station.distanceKm} km", style = MaterialTheme.typography.labelSmall, color = MaterialTheme.colorScheme.onSurfaceVariant)
        }
        Spacer(modifier = Modifier.weight(1f))
        Column {
            Text(text = station.actualArrival ?: station.scheduledArrival ?: "—")
            Text(text = station.actualDeparture ?: station.scheduledDeparture ?: "—", style = MaterialTheme.typography.labelSmall, color = MaterialTheme.colorScheme.onSurfaceVariant)
        }
    }
}
