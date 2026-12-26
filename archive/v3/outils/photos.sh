#!/bin/bash
# photos.sh dossier scenario [args…] : lance le jeu hors écran et enregistre des images
cd "$(dirname "$0")/.."; d="$1"; shift
timeout 50 godot --display-driver x11 --audio-driver Dummy --windowed --resolution 1600x900 --position -4000,-4000 outils/essai.tscn -- --test vues "$d" "$@" 2>&1 | grep -E "ERROR|at:|Error|photo|FIN" | grep -vE "leaked|still in use|core/"
