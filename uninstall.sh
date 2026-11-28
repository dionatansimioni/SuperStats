#!/bin/sh
# Remove o SuperStats do usuário atual.
set -e
DATA="${XDG_DATA_HOME:-$HOME/.local/share}"
kpackagetool6 --type KSysguard/SensorFace --remove io.github.diolinux.superstats
rm -f "$DATA/plasma-systemmonitor/SuperStats.page"
echo "SuperStats removido."
