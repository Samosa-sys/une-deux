#!/bin/bash
# Compile l'appli Android dans export/. La clé (outils/android/) doit être gardée : sans elle, plus de mise à jour possible de l'appli.
cd "$(dirname "$0")/.." || exit 1; K="$PWD/outils/android"; J=$(dirname "$(dirname "$(readlink -f "$(command -v java)")")")
C=$(mktemp -d); mkdir -p "$C/godot"          # réglages à part : ceux de l'éditeur Godot ne changent pas
printf '[gd_resource type="EditorSettings" format=3]\n\n[resource]\nexport/android/java_sdk_path = "%s"\nexport/android/android_sdk_path = "%s"\n' "$J" "$HOME/Android/Sdk" > "$C/godot/editor_settings-4.7.tres"
export XDG_CONFIG_HOME="$C" JAVA_HOME="$J" GODOT_ANDROID_KEYSTORE_RELEASE_PATH="$K/une-deux.keystore" GODOT_ANDROID_KEYSTORE_RELEASE_USER=une-deux GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD="$(cat "$K/mot-de-passe")"
F=$(sed -n 's/^export_path="\(.*\.apk\)"/\1/p' export_presets.cfg)
timeout 100 godot --headless --export-release Android "$F" 2>&1 | grep -vE "^Godot|^$|savepack|first_scan|loading_editor" | tail -${L:-25}; rm -r "$C"
ls -la "$F"
