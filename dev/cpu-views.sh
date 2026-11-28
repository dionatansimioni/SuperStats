# Dentro do contêiner: uso de CPU de cada visão isolada (renderização por software).
export XDG_RUNTIME_DIR=/tmp/rt DISPLAY=:9 LANG=pt_BR.UTF-8 LIBGL_ALWAYS_SOFTWARE=1 QSG_RENDER_LOOP=basic QT_QPA_PLATFORMTHEME=kde
mkdir -p -m700 $XDG_RUNTIME_DIR; Xvfb :9 -screen 0 1600x1100x24 +extension GLX >/dev/null 2>&1 & sleep 2
eval $(dbus-launch --sh-syntax)
kpackagetool6 --type KSysguard/SensorFace --install /w/package >/dev/null 2>&1
D=~/.local/share/plasma-systemmonitor; mkdir -p $D; ksystemstats >/dev/null 2>&1 & sleep 3
for n in ${CASES:-1 4 5 6 7 8}; do
  python3 -I - $n > $D/T$n.page <<'PY'
import sys
n=sys.argv[1]; face=f"Face-90000000000000{n}"
blocks=[b for b in open('/w/page/SuperStats.page').read().split("\n\n") if b.startswith("["+face+"]")]
print("\n\n".join(blocks))
print(f"\n[page]\nTitle=T{n}\nversion=1\nmargin=2\n\n[page][row-0]\nheightMode=balanced\nname=row-0\n\n[page][row-0][column-0]\nname=column-0\n\n[page][row-0][column-0][section-0]\nface={face}\nname=section-0")
PY
  plasma-systemmonitor --page-name T$n >/dev/null 2>&1 & P=$!
  sleep 22; a=$(awk '{print $14+$15}' /proc/$P/stat); sleep 8; b=$(awk '{print $14+$15}' /proc/$P/stat)
  echo "visao $n: $(( (b-a)*100/(8*$(getconf CLK_TCK)) ))% de um núcleo"; kill $P; sleep 3
done
