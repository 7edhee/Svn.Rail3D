package com.example.traintracker.ui.theme

import androidx.compose.foundation.isSystemInDarkTheme
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.dynamicDarkColorScheme
import androidx.compose.material3.dynamicLightColorScheme
import androidx.compose.material3.lightColorScheme
import androidx.compose.material3.darkColorScheme
import androidx.compose.runtime.Composable
import androidx.compose.runtime.SideEffect
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.platform.LocalView
import android.view.View

private val DarkColorScheme = darkColorScheme(
    primary = MD_theme_dark_primary,
    secondary = MD_theme_dark_secondary,
    surface = MD_theme_dark_surface,
    background = MD_theme_dark_background,
    error = MD_theme_dark_error,
    primaryContainer = MD_theme_dark_primaryContainer,
    secondaryContainer = MD_theme_dark_secondaryContainer,
    onPrimary = MD_theme_dark_onPrimary,
    onSecondary = MD_theme_dark_onSecondary,
    onSurface = MD_theme_dark_onSurface,
    onBackground = MD_theme_dark_onBackground,
    surfaceVariant = MD_theme_dark_surfaceContainer,
    onSurfaceVariant = MD_theme_dark_onSurfaceVariant,
    outline = MD_theme_dark_outline,
    outlineVariant = MD_theme_dark_outlineVariant,
    inverseSurface = MD_theme_dark_inverseSurface,
    inverseOnSurface = MD_theme_dark_inverseOnSurface,
    inversePrimary = MD_theme_dark_inversePrimary,
    surfaceTint = MD_theme_dark_surfaceTint
)

private val LightColorScheme = lightColorScheme(
    primary = MD_theme_light_primary,
    secondary = MD_theme_light_secondary,
    surface = MD_theme_light_surface,
    background = MD_theme_light_background,
    error = MD_theme_light_error,
    primaryContainer = MD_theme_light_primaryContainer,
    secondaryContainer = MD_theme_light_secondaryContainer,
    onPrimary = MD_theme_light_onPrimary,
    onSecondary = MD_theme_light_onSecondary,
    onSurface = MD_theme_light_onSurface,
    onBackground = MD_theme_light_onBackground,
    surfaceVariant = MD_theme_light_surfaceContainer,
    onSurfaceVariant = MD_theme_light_onSurfaceVariant,
    outline = MD_theme_light_outline,
    outlineVariant = MD_theme_light_outlineVariant,
    inverseSurface = MD_theme_light_inverseSurface,
    inverseOnSurface = MD_theme_light_inverseOnSurface,
    inversePrimary = MD_theme_light_inversePrimary,
    surfaceTint = MD_theme_light_surfaceTint
)

@Composable
fun TrainTrackerTheme(
    darkTheme: Boolean = isSystemInDarkTheme(),
    content: @Composable () -> Unit
) {
    val colorScheme = if (darkTheme) DarkColorScheme else LightColorScheme
    MaterialTheme(
        colorScheme = colorScheme,
        typography = TrainTrackerTypography,
        content = content
    )
}
