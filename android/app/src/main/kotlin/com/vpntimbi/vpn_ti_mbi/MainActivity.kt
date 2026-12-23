package com.vpntimbi.vpn_ti_mbi

import android.provider.Settings
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.security.MessageDigest
import java.util.Locale

class MainActivity : FlutterActivity() {
    private val channelName = "vpn_ti_mbi/device_identity"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "getStableHwid" -> {
                        try {
                            result.success(createStableHwid())
                        } catch (error: Exception) {
                            result.error(
                                "HWID_UNAVAILABLE",
                                "Impossible de lire l'identifiant Android de cet appareil.",
                                null
                            )
                        }
                    }
                    else -> result.notImplemented()
                }
            }
    }

    private fun createStableHwid(): String {
        val androidId = Settings.Secure.getString(
            applicationContext.contentResolver,
            Settings.Secure.ANDROID_ID
        )?.trim()?.lowercase(Locale.ROOT)

        if (androidId.isNullOrEmpty() || androidId == "9774d56d682e549c") {
            throw IllegalStateException("ANDROID_ID absent ou invalide")
        }

        // Préfixe propre à l'application : ce n'est pas un secret cryptographique.
        // L'ANDROID_ID brut reste dans le processus Android et n'est jamais transmis.
        val input = "VPN_TI_MBI_HWID_V1|$androidId"
        val digest = MessageDigest.getInstance("SHA-256")
            .digest(input.toByteArray(Charsets.UTF_8))
        val hex = digest.joinToString("") {
            "%02X".format(Locale.ROOT, it.toInt() and 0xFF)
        }
        return "TI-" + hex.take(16).chunked(4).joinToString("-")
    }
}
