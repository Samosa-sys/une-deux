#!/bin/bash
# comme photos.sh, mais dans un écran virtuel à part (mutter) : photos_virtuel.sh LxH nom dossier scenario [args]
cd "$(dirname "$0")/.." || exit 1; R=$1; N=$2; shift 2
timeout 50 dbus-run-session -- mutter --headless --no-x11 --virtual-monitor $R --wayland-display $N -- godot --display-driver wayland --audio-driver Dummy --disable-vsync --windowed --resolution $R outils/essai.tscn -- --test vues "$@" 2>&1 | grep -E "ERROR|SCRIPT|photo|FIN" | grep -vE "leaked|still in use|core/"
