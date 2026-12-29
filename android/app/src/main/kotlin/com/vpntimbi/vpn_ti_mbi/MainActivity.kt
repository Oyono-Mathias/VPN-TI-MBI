package com.vpntimbi.vpn_ti_mbi

import android.content.Intent
import android.net.VpnService
import android.os.Handler
import android.os.Looper
import android.provider.Settings
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import org.json.JSONObject
import java.security.MessageDigest
import java.util.Locale

class MainActivity : FlutterActivity() {
    private val identityChannelName = "vpn_ti_mbi/device_identity"
    private val vpnChannelName = "vpn_ti_mbi/vpn"
    private var pendingVpnResult: MethodChannel.Result? = null
    private var pendingVpnConfiguration: Map<String, Any?>? = null
    private val mainHandler = Handler(Looper.getMainLooper())

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, identityChannelName)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "getStableHwid" -> try {
                        result.success(createStableHwid())
                    } catch (error: Exception) {
                        result.error("HWID_UNAVAILABLE", "Impossible de lire l'identifiant Android de cet appareil.", null)
                    }
                    "getAppVersion" -> try {
                        val info = packageManager.getPackageInfo(packageName, 0)
                        result.success(info.versionName ?: "Version inconnue")
                    } catch (error: Exception) {
                        result.error("APP_VERSION_UNAVAILABLE", "Impossible de lire la version installée.", null)
                    }
                    else -> result.notImplemented()
                }
            }
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, vpnChannelName)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "getVpnStatus" -> result.success(VpnTunnelService.readStatus(this))
                    "connectVpn" -> {
                        val arguments = call.arguments as? Map<*, *>
                        val configuration = arguments?.get("configuration") as? Map<*, *>
                        if (configuration.isNullOrEmpty()) {
                            result.success(mapOf("state" to VpnTunnelService.STATE_DISCONNECTED,
                                "message" to "Configuration sécurisée indisponible. Connexion refusée."))
                        } else {
                            requestVpnPermission(result, configuration.entries.associate { it.key.toString() to it.value })
                        }
                    }
                    "disconnectVpn" -> {
                        VpnTunnelService.setDisconnected(this)
                        stopService(Intent(this, VpnTunnelService::class.java))
                        result.success(VpnTunnelService.readStatus(this))
                    }
                    else -> result.notImplemented()
                }
            }
    }

    private fun requestVpnPermission(result: MethodChannel.Result, configuration: Map<String, Any?>) {
        if (pendingVpnResult != null) {
            result.error("VPN_REQUEST_PENDING", "Une demande VPN est déjà en cours.", null)
            return
        }
        val permissionIntent = VpnService.prepare(this)
        if (permissionIntent == null) startVpnService(result, configuration)
        else {
            pendingVpnResult = result
            pendingVpnConfiguration = configuration
            try {
                startActivityForResult(permissionIntent, REQUEST_VPN_PERMISSION)
            } catch (error: Exception) {
                pendingVpnResult = null
                pendingVpnConfiguration = null
                VpnTunnelService.setDisconnected(this, "Connexion sécurisée indisponible.")
                result.success(VpnTunnelService.readStatus(this))
            }
        }
    }

    @Deprecated("Réponse de l’autorisation VPN Android.")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        if (requestCode != REQUEST_VPN_PERMISSION) return
        val result = pendingVpnResult ?: return
        val configuration = pendingVpnConfiguration
        pendingVpnResult = null
        pendingVpnConfiguration = null
        if (resultCode == RESULT_OK && !configuration.isNullOrEmpty()) startVpnService(result, configuration)
        else {
            VpnTunnelService.setDisconnected(this, "Autorisation VPN non accordée.")
            result.success(VpnTunnelService.readStatus(this))
        }
    }

    private fun startVpnService(result: MethodChannel.Result, configuration: Map<String, Any?>) {
        try {
            val intent = Intent(this, VpnTunnelService::class.java)
                .setAction(VpnTunnelService.ACTION_CONNECT)
                .putExtra("verified_configuration", JSONObject(configuration).toString())
            startService(intent)
            mainHandler.postDelayed({ result.success(VpnTunnelService.readStatus(this)) }, 350)
        } catch (error: Exception) {
            VpnTunnelService.setDisconnected(this, "Connexion sécurisée indisponible.")
            result.success(VpnTunnelService.readStatus(this))
        }
    }

    private fun createStableHwid(): String {
        val androidId = Settings.Secure.getString(applicationContext.contentResolver, Settings.Secure.ANDROID_ID)
            ?.trim()?.lowercase(Locale.ROOT)
        if (androidId.isNullOrEmpty() || androidId == "9774d56d682e549c") {
            throw IllegalStateException("ANDROID_ID absent ou invalide")
        }
        // L'ANDROID_ID brut reste local et n'est jamais transmis.
        val input = "VPN_TI_MBI_HWID_V1|$androidId"
        val digest = MessageDigest.getInstance("SHA-256").digest(input.toByteArray(Charsets.UTF_8))
        val hex = digest.joinToString("") { "%02X".format(Locale.ROOT, it.toInt() and 0xFF) }
        return "TI-" + hex.take(16).chunked(4).joinToString("-")
    }

    companion object { private const val REQUEST_VPN_PERMISSION = 7201 }
}