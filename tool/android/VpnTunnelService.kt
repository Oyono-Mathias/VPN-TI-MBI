package com.vpntimbi.vpn_ti_mbi

import android.content.Context
import android.content.Intent
import android.net.VpnService
import org.json.JSONObject

/** Service fermé : aucun tunnel n'est lancé sans profil signé vérifié en amont. */
class VpnTunnelService : VpnService() {
    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        when (intent?.action) {
            ACTION_CONNECT -> {
                setState(this, STATE_CONNECTING, "")
                val config = intent.getStringExtra("verified_configuration")
                if (config.isNullOrBlank()) {
                    setState(this, STATE_DISCONNECTED, "Configuration sécurisée indisponible. Connexion refusée.")
                } else if (VpnService.prepare(this) != null) {
                    setState(this, STATE_DISCONNECTED, "Autorisation VPN nécessaire.")
                } else {
                    try {
                        JSONObject(config)
                        // Xray ne démarre pas encore : le branchement au serveur reste à faire.
                        setState(this, STATE_DISCONNECTED, "Serveur VPN non configuré. Connexion refusée.")
                    } catch (_: Exception) {
                        setState(this, STATE_DISCONNECTED, "Configuration VPN invalide. Connexion refusée.")
                    }
                }
                stopSelf(startId)
            }
            ACTION_DISCONNECT -> {
                setState(this, STATE_DISCONNECTED, "")
                stopSelf(startId)
            }
            else -> stopSelf(startId)
        }
        return START_NOT_STICKY
    }

    companion object {
        const val ACTION_CONNECT = "com.vpntimbi.vpn_ti_mbi.CONNECT"
        const val ACTION_DISCONNECT = "com.vpntimbi.vpn_ti_mbi.DISCONNECT"
        const val STATE_DISCONNECTED = "disconnected"
        const val STATE_CONNECTING = "connecting"
        const val STATE_ERROR = "error"
        private const val PREFS = "vpn_tunnel_state"
        private const val KEY_STATE = "state"
        private const val KEY_MESSAGE = "message"

        fun setDisconnected(context: Context, message: String = "") = setState(context, STATE_DISCONNECTED, message)
        fun setError(context: Context, message: String) = setState(context, STATE_ERROR, message)

        private fun setState(context: Context, state: String, message: String) {
            context.getSharedPreferences(PREFS, Context.MODE_PRIVATE).edit()
                .putString(KEY_STATE, state).putString(KEY_MESSAGE, message).apply()
        }

        fun readStatus(context: Context): Map<String, String> {
            val prefs = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
            return mapOf(
                "state" to (prefs.getString(KEY_STATE, STATE_DISCONNECTED) ?: STATE_DISCONNECTED),
                "message" to (prefs.getString(KEY_MESSAGE, "") ?: "")
            )
        }
    }
}