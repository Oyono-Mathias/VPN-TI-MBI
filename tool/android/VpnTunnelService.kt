package com.vpntimbi.vpn_ti_mbi

import android.content.Context
import android.content.Intent
import android.net.VpnService
import android.os.IBinder

/**
 * Service de préparation. Sans profil serveur signé, aucun TUN n'est créé.
 */
class VpnTunnelService : VpnService() {
    override fun onBind(intent: Intent?): IBinder? = super.onBind(intent)

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        when (intent?.action) {
            ACTION_CONNECT -> {
                setState(this, STATE_CONNECTING, "")
                if (prepare(this) != null) {
                    setState(this, STATE_ERROR, "Autorisation VPN nécessaire.")
                } else {
                    // Aucun serveur/profil signé : ne pas appeler Builder.establish().
                    setState(this, STATE_ERROR, "En attente d’activation par ton revendeur")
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

        fun setDisconnected(context: Context) = setState(context, STATE_DISCONNECTED, "")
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