#!/usr/bin/env python3
"""Configure le plugin Google Services après la génération Android de Flutter."""

from pathlib import Path
import json
import re
import shutil

ROOT = Path(__file__).resolve().parents[1]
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
        plugin_block(settings_kts, 'id("com.google.gms.google-services") version "4.4.4" apply false')
    elif settings_groovy.exists():
        plugin_block(settings_groovy, "id 'com.google.gms.google-services' version '4.4.4' apply false")
    else:
        raise RuntimeError("Fichier settings.gradle(.kts) introuvable.")

    if app_kts.exists():
        plugin_block(app_kts, 'id("com.google.gms.google-services")')
        content = app_kts.read_text(encoding="utf-8")
        content = re.sub(r"minSdk\s*=\s*flutter\.minSdkVersion", "minSdk = 23", content)
        app_kts.write_text(content, encoding="utf-8")
    elif app_groovy.exists():
        plugin_block(app_groovy, "id 'com.google.gms.google-services'")
        content = app_groovy.read_text(encoding="utf-8")
        content = re.sub(r"minSdkVersion\s+flutter\.minSdkVersion", "minSdkVersion 23", content)
        app_groovy.write_text(content, encoding="utf-8")
    else:
        raise RuntimeError("Fichier app/build.gradle(.kts) introuvable.")

    manifest = ROOT / "android" / "app" / "src" / "main" / "AndroidManifest.xml"
    manifest_text = manifest.read_text(encoding="utf-8")
    if "android.permission.INTERNET" not in manifest_text:
        manifest_text = manifest_text.replace(
            "<manifest",
            '<manifest',
            1,
        )
        manifest_text = re.sub(
            r"(<manifest[^>]*>)",
            r'\1\n    <uses-permission android:name="android.permission.INTERNET" />',
            manifest_text,
            count=1,
        )
        manifest.write_text(manifest_text, encoding="utf-8")

    APP_CONFIG.parent.mkdir(parents=True, exist_ok=True)
    shutil.copy2(CONFIG, APP_CONFIG)
    print(f"Firebase Android configuré : {project_id} / {package_name}")
    print(f"Fichier installé : {APP_CONFIG.relative_to(ROOT)}")


if __name__ == "__main__":
    main()
