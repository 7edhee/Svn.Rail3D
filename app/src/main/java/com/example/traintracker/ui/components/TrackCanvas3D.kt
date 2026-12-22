package com.example.traintracker.ui.components

import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.material3.*
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.unit.dp
import com.example.traintracker.model.LiveTrainStatus
import com.example.traintracker.model.Station
import com.example.traintracker.ui.theme.TrainTrackerTheme

@Composable
fun TrackCanvas3D(
    stations: List<Station>,
    liveStatus: LiveTrainStatus?,
    modifier: Modifier = Modifier
) {
    Column(
        modifier = modifier.fillMaxSize().height(400.dp).padding(16.dp)
    ) {
        Text(
            text = "🚂 3D Track View",
            style = MaterialTheme.typography.titleLarge,
            color = MaterialTheme.colorScheme.primary
        )
        Spacer(modifier = Modifier.height(16.dp))
        Text(
            text = "Train: ${liveStatus?.trainNumber ?: "—"}",
            style = MaterialTheme.typography.bodyMedium
        )
        Text(
            text = "Status: ${if (liveStatus?.isCancelled == true) "Cancelled" else if (liveStatus?.isRunning == true) "Running" else "Stopped"}",
            style = MaterialTheme.typography.bodyMedium
        )
        Text(
            text = "Current Station: ${liveStatus?.currentStation ?: "—"}",
            style = MaterialTheme.typography.bodyMedium
        )
        if (liveStatus?.delayMinutes != null && liveStatus.delayMinutes > 0) {
            Text(
                text = "Delay: +${liveStatus.delayMinutes} min",
                style = MaterialTheme.typography.bodySmall,
                color = MaterialTheme.colorScheme.error
            )
        }
        Spacer(modifier = Modifier.height(16.dp))
        Text(
            text = "Stations (${stations.size}):",
            style = MaterialTheme.typography.bodyMedium
        )
        for (station in stations) {
            Text(
                text = "• ${station.stationName} (${station.stationCode})",
                style = MaterialTheme.typography.bodySmall
            )
        }
    }
}
