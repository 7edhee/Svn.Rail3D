package com.example.traintracker.ui

import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.material3.Scaffold
import androidx.compose.material3.Text
import androidx.compose.material3.TopAppBar
import androidx.compose.material3.NavigationBar
import androidx.compose.material3.NavigationBarItem
import androidx.compose.material3.MaterialTheme
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.unit.dp
import androidx.compose.material3.Surface
import androidx.compose.material3.SnackbarHost
import androidx.compose.material3.SnackbarHostState
import com.example.traintracker.ui.screens.FavoritesScreen
import com.example.traintracker.ui.screens.Route3DScreen
import com.example.traintracker.ui.screens.RouteListScreen
import com.example.traintracker.ui.screens.SearchBetweenScreen
import com.example.traintracker.ui.screens.SettingsScreen

sealed class Screen {
    object Home : Screen()
    object LiveTracking : Screen()
    object Route3D : Screen()
    object RouteList : Screen()
    object SearchBetween : Screen()
    object Favorites : Screen()
    object Settings : Screen()
}

private val ALL_SCREENS = listOf(
    Screen.Home,
    Screen.LiveTracking,
    Screen.Route3D,
    Screen.RouteList,
    Screen.SearchBetween,
    Screen.Favorites,
    Screen.Settings
)

@Composable
fun TrainTrackerNavigation() {
    var selectedScreen by remember { mutableStateOf<Screen>(Screen.Home) }

    Scaffold(
        bottomBar = {
            NavigationBar(
                containerColor = MaterialTheme.colorScheme.surface
            ) {
                ALL_SCREENS.forEach { screen ->
                    val selected = screen == selectedScreen
                    NavigationBarItem(
                        selected = selected,
                        onClick = { selectedScreen = screen },
                        icon = {
                            Text(text = screenIcon(screen), style = MaterialTheme.typography.bodyMedium)
                        },
                        label = {
                            Text(text = screenLabel(screen))
                        }
                    )
                }
            }
        },
        snackbarHost = { SnackbarHost(hostState = remember { SnackbarHostState() }) }
    ) { padding ->
        when (selectedScreen) {
            Screen.Home -> HomeScreen(onTrackClick = { selectedScreen = Screen.LiveTracking })
            Screen.LiveTracking -> LiveTrackingScreen()
            Screen.Route3D -> Route3DScreen()
            Screen.RouteList -> RouteListScreen()
            Screen.SearchBetween -> SearchBetweenScreen()
            Screen.Favorites -> FavoritesScreen()
            Screen.Settings -> SettingsScreen()
        }
    }
}

private fun screenIcon(screen: Screen): String = when (screen) {
    Screen.Home -> "🏠"
    Screen.LiveTracking -> "🚂"
    Screen.Route3D -> "📊"
    Screen.RouteList -> "📋"
    Screen.SearchBetween -> "🔀"
    Screen.Favorites -> "⭐"
    Screen.Settings -> "⚙️"
}

private fun screenLabel(screen: Screen): String = when (screen) {
    Screen.Home -> "Home"
    Screen.LiveTracking -> "Track"
    Screen.Route3D -> "3D View"
    Screen.RouteList -> "Route"
    Screen.SearchBetween -> "Search"
    Screen.Favorites -> "Favorites"
    Screen.Settings -> "Settings"
}
