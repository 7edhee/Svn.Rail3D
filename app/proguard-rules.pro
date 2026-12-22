# Add project specific ProGuard rules here.
# By default, the flags in this file are appended to flags specified
# in C:\Users\adhee\opencode\IndianTrainTracker\build.gradle
# and can be overridden there.

# Keep Compose
-keep class androidx.compose.** { *; }

# Keep Hilt
-keep class com.example.traintracker.di.** { *; }
-keep @interface dagger.hilt.EntryPoint
-keep @interface dagger.hilt.InstallIn
-keep @interface javax.inject.Inject
-keep @interface javax.inject.Singleton
-keep @interface javax.inject.Provider
-keep @interface javax.inject.Qualifier
-keep @interface javax.inject.Scope

# Keep model classes
-keep class com.example.traintracker.model.** { *; }

# Retrofit
-keep class retrofit2.** { *; }
-keepclasseswithmembers class * {
    @retrofit2.http.* <methods>;
}

# Room
-keep class androidx.room.** { *; }
