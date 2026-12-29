#!/usr/bin/env python3
"""Configure Firebase et l'identité native Android après la génération Flutter."""

from pathlib import Path
import json
import re
import shutil

ROOT = Path(__file__).resolve().parents[1]
KOTLIN_MAIN_ACTIVITY = r"""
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
    private val shareChannelName = "vpn_ti_mbi/share"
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
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, shareChannelName)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "getShareStatus", "setShareEnabled" -> result.success(mapOf(
                        "available" to false,
                        "http" to mapOf("port" to 44355, "enabled" to false, "uploadBytes" to null, "downloadBytes" to null),
                        "socks" to mapOf("port" to 10808, "enabled" to false, "uploadBytes" to null, "downloadBytes" to null)
                    ))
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
"""
CONFIG = ROOT / "firebase" / "google-services.json"
APP_CONFIG = ROOT / "android" / "app" / "google-services.json"


def plugin_block(path: Path, plugin_line: str) -> None:
    content = path.read_text(encoding="utf-8")
    if "com.google.gms.google-services" in content:
        return
    match = re.search(r"(?ms)^plugins\s*\{.*?^\}", content)
    if not match:
        raise RuntimeError(f"Bloc plugins introuvable dans {path}")
    block = match.group(0)
    closing = block.rfind("}")
    updated = block[:closing] + f"    {plugin_line}\n" + block[closing:]
    path.write_text(content[:match.start()] + updated + content[match.end():], encoding="utf-8")



def configure_release_signing(path: Path, kotlin_dsl: bool) -> None:
    """Force la signature Release avec le certificat fourni temporairement par GitHub Actions."""
    content = path.read_text(encoding="utf-8")
    marker = "vpnTiMbiRelease"
    if marker in content:
        raise RuntimeError(f"La configuration de signature existe déjà dans {path}")

    if kotlin_dsl:
        signing_block = r"""

// Signature permanente : les valeurs sensibles viennent uniquement de l'environnement CI.
android {
    signingConfigs {
        create("vpnTiMbiRelease") {
            val keystorePath = System.getenv("ANDROID_KEYSTORE_PATH")
                ?: throw GradleException("ANDROID_KEYSTORE_PATH absent : signature Release interdite.")
            storeFile = file(keystorePath)
            storePassword = System.getenv("ANDROID_KEYSTORE_PASSWORD")
                ?: throw GradleException("ANDROID_KEYSTORE_PASSWORD absent : signature Release interdite.")
            keyAlias = System.getenv("ANDROID_KEY_ALIAS")
                ?: throw GradleException("ANDROID_KEY_ALIAS absent : signature Release interdite.")
            keyPassword = System.getenv("ANDROID_KEY_PASSWORD")
                ?: throw GradleException("ANDROID_KEY_PASSWORD absent : signature Release interdite.")
        }
    }
    buildTypes {
        getByName("release") {
            signingConfig = signingConfigs.getByName("vpnTiMbiRelease")
        }
    }
}
"""
    else:
        signing_block = r"""

// Signature permanente : les valeurs sensibles viennent uniquement de l'environnement CI.
android {
    signingConfigs {
        vpnTiMbiRelease {
            def keystorePath = System.getenv("ANDROID_KEYSTORE_PATH")
            if (!keystorePath) throw new GradleException("ANDROID_KEYSTORE_PATH absent : signature Release interdite.")
            storeFile file(keystorePath)
            storePassword System.getenv("ANDROID_KEYSTORE_PASSWORD") ?: throw new GradleException("ANDROID_KEYSTORE_PASSWORD absent : signature Release interdite.")
            keyAlias System.getenv("ANDROID_KEY_ALIAS") ?: throw new GradleException("ANDROID_KEY_ALIAS absent : signature Release interdite.")
            keyPassword System.getenv("ANDROID_KEY_PASSWORD") ?: throw new GradleException("ANDROID_KEY_PASSWORD absent : signature Release interdite.")
        }
    }
    buildTypes {
        release {
            signingConfig signingConfigs.vpnTiMbiRelease
        }
    }
}
"""
    path.write_text(content.rstrip() + "\n" + signing_block, encoding="utf-8")



def main() -> None:
    config = json.loads(CONFIG.read_text(encoding="utf-8"))
    project_id = config["project_info"]["project_id"]
    package_name = config["client"][0]["client_info"]["android_client_info"]["package_name"]
    if project_id != "vpn-ti-mbi-facf5":
        raise RuntimeError(f"Projet Firebase inattendu : {project_id}")
    if package_name != "com.vpntimbi.vpn_ti_mbi":
        raise RuntimeError(f"Package Android inattendu : {package_name}")

    settings_kts = ROOT / "android" / "settings.gradle.kts"
    settings_groovy = ROOT / "android" / "settings.gradle"
    app_kts = ROOT / "android" / "app" / "build.gradle.kts"
    app_groovy = ROOT / "android" / "app" / "build.gradle"

    if settings_kts.exists():
        plugin_block(settings_kts, 'id("com.google.gms.google-services") version "4.6.0" apply false')
    elif settings_groovy.exists():
        plugin_block(settings_groovy, "id 'com.google.gms.google-services' version '4.6.0' apply false")
    else:
        raise RuntimeError("Fichier settings.gradle(.kts) introuvable.")

    if app_kts.exists():
        plugin_block(app_kts, 'id("com.google.gms.google-services")')
        content = app_kts.read_text(encoding="utf-8")
        content = re.sub(r"minSdk\s*=\s*flutter\.minSdkVersion", "minSdk = 24", content)
        content = re.sub(r"versionCode\s*=\s*flutter\.versionCode", "versionCode = flutter.versionCode", content)
        content = re.sub(r"versionName\s*=\s*flutter\.versionName", "versionName = flutter.versionName", content)
        # Les APK séparés Flutter filtrent réellement les bibliothèques précompilées.
        # Ne pas ajouter ndk.abiFilters ici : cela ne filtre pas toutes les dépendances
        # natives déjà compilées et entre en conflit avec --split-per-abi.
        app_kts.write_text(content, encoding="utf-8")
        configure_release_signing(app_kts, kotlin_dsl=True)
    elif app_groovy.exists():
        plugin_block(app_groovy, "id 'com.google.gms.google-services'")
        content = app_groovy.read_text(encoding="utf-8")
        content = re.sub(r"minSdkVersion\s+flutter\.minSdkVersion", "minSdkVersion 24", content)
        content = re.sub(r"versionCode\s+flutter\.versionCode", "versionCode flutter.versionCode", content)
        content = re.sub(r"versionName\s+flutter\.versionName", "versionName flutter.versionName", content)
        # Les APK séparés Flutter filtrent réellement les bibliothèques précompilées.
        # Ne pas ajouter ndk.abiFilters ici : cela ne filtre pas toutes les dépendances
        # natives déjà compilées et entre en conflit avec --split-per-abi.
        app_groovy.write_text(content, encoding="utf-8")
        configure_release_signing(app_groovy, kotlin_dsl=False)
    else:
        raise RuntimeError("Fichier app/build.gradle(.kts) introuvable.")

    # Installer le service VPN depuis une source conservée hors du projet Android généré.
    kotlin_dir = ROOT / "android" / "app" / "src" / "main" / "kotlin" / "com" / "vpntimbi" / "vpn_ti_mbi"
    kotlin_dir.mkdir(parents=True, exist_ok=True)
    shutil.copy2(ROOT / "tool" / "android" / "VpnTunnelService.kt", kotlin_dir / "VpnTunnelService.kt")

    # L'AAR officiel est construit depuis les sources dans GitHub Actions.
    aar = ROOT / "android" / "app" / "libs" / "libXray.aar"
    if not aar.is_file() or aar.stat().st_size < 1_000_000:
        raise RuntimeError("Moteur Xray absent ou incomplet : android/app/libs/libXray.aar")

    def add_xray_dependency(path: Path) -> None:
        content = path.read_text(encoding="utf-8")
        dependency = '    implementation(files("libs/libXray.aar"))'
        if dependency in content:
            return
        match = re.search(r"(?ms)^dependencies\s*\{.*?^\}", content)
        if match:
            block = match.group(0)
            content = content[:match.start()] + block[:-1] + dependency + "\n}" + content[match.end():]
        else:
            # Les modèles Flutter récents peuvent ne pas créer de bloc dependencies.
            # On le crée explicitement pour déclarer la bibliothèque locale libXray.
            content = content.rstrip() + "\n\ndependencies {\n" + dependency + "\n}\n"
        path.write_text(content, encoding="utf-8")

    if app_kts.exists():
        add_xray_dependency(app_kts)
    elif app_groovy.exists():
        add_xray_dependency(app_groovy)

    manifest = ROOT / "android" / "app" / "src" / "main" / "AndroidManifest.xml"
    manifest_text = manifest.read_text(encoding="utf-8")
    if ".VpnTunnelService" not in manifest_text:
        service_entry = '''
        <service
            android:name=".VpnTunnelService"
            android:permission="android.permission.BIND_VPN_SERVICE"
            android:exported="false">
            <intent-filter>
                <action android:name="android.net.VpnService" />
            </intent-filter>
        </service>
'''
        manifest_text = manifest_text.replace("</application>", service_entry + "    </application>")
        manifest.write_text(manifest_text, encoding="utf-8")

    manifest_text = manifest.read_text(encoding="utf-8")
    if "android.permission.INTERNET" not in manifest_text:
        manifest_text = re.sub(
            r"(<manifest[^>]*>)",
            r'\1\n    <uses-permission android:name="android.permission.INTERNET" />',
            manifest_text,
            count=1,
        )
        manifest.write_text(manifest_text, encoding="utf-8")

    APP_CONFIG.parent.mkdir(parents=True, exist_ok=True)
    shutil.copy2(CONFIG, APP_CONFIG)

    # Le projet Android est généré par flutter create à chaque build CI.
    kotlin_main = (
        ROOT / "android" / "app" / "src" / "main" / "kotlin"
        / "com" / "vpntimbi" / "vpn_ti_mbi" / "MainActivity.kt"
    )
    kotlin_main.parent.mkdir(parents=True, exist_ok=True)
    kotlin_main.write_text(KOTLIN_MAIN_ACTIVITY, encoding="utf-8")
    print(f"Activité Android HWID installée : {kotlin_main.relative_to(ROOT)}")
    print(f"Firebase Android configuré : {project_id} / {package_name}")


if __name__ == "__main__":
    main()
