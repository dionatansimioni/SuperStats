#!/bin/sh
# Instala (ou atualiza) o SuperStats para o usuário atual. Não use sudo.
set -e
cd "$(dirname "$0")"
[ "$(id -u)" != 0 ] || { echo "Rode como o seu usuário, sem sudo." >&2; exit 1; }
command -v kpackagetool6 >/dev/null || { echo "kpackagetool6 não encontrado (é preciso o Plasma 6)." >&2; exit 1; }

ID=io.github.diolinux.superstats
DATA="${XDG_DATA_HOME:-$HOME/.local/share}"
if [ -d "$DATA/ksysguard/sensorfaces/$ID" ]; then ACTION=--upgrade; else ACTION=--install; fi
kpackagetool6 --type KSysguard/SensorFace $ACTION package

mkdir -p "$DATA/plasma-systemmonitor"
PAGE="$DATA/plasma-systemmonitor/SuperStats.page"
if [ -f "$PAGE" ] && ! cmp -s page/SuperStats.page "$PAGE"; then
    cp "$PAGE" "$PAGE.bak"
    echo "A página anterior foi salva em $PAGE.bak"
fi
cp page/SuperStats.page "$PAGE"
echo "Pronto. Feche e abra o Monitor do Sistema e escolha a página SuperStats."
