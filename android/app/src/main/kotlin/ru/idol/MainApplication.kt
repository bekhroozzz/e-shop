package ru.idol

import android.app.Application
import com.yandex.mapkit.MapKitFactory

class MainApplication : Application() {
    override fun onCreate() {
        val key = BuildConfig.YANDEX_MAP_API_KEY
        if (key.isNotEmpty()) {
            MapKitFactory.setLocale("ru_RU")
            MapKitFactory.setApiKey(key)
        }
        super.onCreate()
    }
}
