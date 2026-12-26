#!/bin/bash
# refait les portraits puis les modèles 3D (trois Blender en parallèle). Argument : liste d'identifiants, ou « tous »
cd "$(dirname "$0")/.."
for m in ${2:-portraits modeles}; do
  for k in 0 1 2; do blender -b -t 3 --factory-startup -P outils/persos.py -- $m "${1:-tous}" $k/3 2>&1 | grep -E "Error|line [0-9]" & done; wait
done
echo FINI
