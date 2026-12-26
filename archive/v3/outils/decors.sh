#!/bin/bash
cd "$(dirname "$0")/.."
D(){ blender -b -t 2 --factory-startup -P outils/decors.py -- "$@" 2>&1 | grep -E "Error|line [0-9]|DECOR"; }
D ballon but 0 1 titre & D 2 3 4 & D 5 6 7 & wait
