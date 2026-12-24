#!/usr/bin/env python3
"""Configure Firebase et l'identité native Android après la génération Flutter."""

from pathlib import Path
import json
import re
import shutil

ROOT = Path(__file__).resolve().parents[1]
KOTLIN_MAIN_ACTIVITY = r"""package com.vpntimbi.vpn_ti_mbi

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
        content = re.sub(r"minSdk\s*=\s*flutter\.minSdkVersion", "minSdk = 23", content)
        app_kts.write_text(content, encoding="utf-8")
        configure_release_signing(app_kts, kotlin_dsl=True)
    elif app_groovy.exists():
        plugin_block(app_groovy, "id 'com.google.gms.google-services'")
        content = app_groovy.read_text(encoding="utf-8")
        content = re.sub(r"minSdkVersion\s+flutter\.minSdkVersion", "minSdkVersion 23", content)
        app_groovy.write_text(content, encoding="utf-8")
        configure_release_signing(app_groovy, kotlin_dsl=False)
    else:
        raise RuntimeError("Fichier app/build.gradle(.kts) introuvable.")

    manifest = ROOT / "android" / "app" / "src" / "main" / "AndroidManifest.xml"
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
