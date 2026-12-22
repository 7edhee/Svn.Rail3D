package com.example.traintracker.ui

import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.width
import androidx.compose.material3.*
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.unit.dp
import com.example.traintracker.ui.theme.TrainTrackerTheme

@Composable
fun HomeScreen(
    onTrackClick: () -> Unit
) {
    Column(
        modifier = Modifier.fillMaxWidth().padding(16.dp)
    ) {
        Text(
            text = "Train Tracker India",
            style = MaterialTheme.typography.displaySmall,
            modifier = Modifier.padding(bottom = 8.dp)
        )
        Text(
            text = "Live running status & 3D route visualization for Indian trains",
            style = MaterialTheme.typography.bodyMedium,
            modifier = Modifier.padding(bottom = 24.dp)
        )

        quickActionCard(
            title = "Track Train",
            subtitle = "Enter train number & view live status",
            icon = "🚂",
            onClick = onTrackClick
        )

        quickActionCard(
            title = "3D Track View",
            subtitle = "Visualize train moving on 3D track",
            icon = "📊",
            onClick = { /* handled by nav bar */ }
        )

        quickActionCard(
            title = "Train Route",
            subtitle = "Full station-wise schedule",
            icon = "📋",
            onClick = { /* handled by nav bar */ }
        )

        quickActionCard(
            title = "Between Stations",
            subtitle = "Search trains source → destination",
            icon = "🔀",
            onClick = { /* handled by nav bar */ }
        )
    }
}

@Composable
private fun quickActionCard(
    title: String,
    subtitle: String,
    icon: String,
    onClick: () -> Unit
) {
    Card(
        modifier = Modifier.fillMaxWidth().padding(bottom = 12.dp).clickable(onClick = onClick),
        elevation = CardDefaults.cardElevation(defaultElevation = 2.dp)
    ) {
        Row(
            modifier = Modifier.padding(16.dp),
            verticalAlignment = Alignment.CenterVertically
        ) {
            Text(text = icon, style = MaterialTheme.typography.titleLarge)
            Spacer(modifier = Modifier.width(12.dp))
            Column {
                Text(text = title, style = MaterialTheme.typography.titleMedium)
                Text(text = subtitle, style = MaterialTheme.typography.bodySmall, color = MaterialTheme.colorScheme.onSurfaceVariant)
            }
        }
    }
}
