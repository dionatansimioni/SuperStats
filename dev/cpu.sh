# Dentro do contêiner: uso de CPU em regime (10 s, depois da carga inicial). Renderização por software.
export XDG_RUNTIME_DIR=/tmp/rt DISPLAY=:9 LANG=pt_BR.UTF-8 LIBGL_ALWAYS_SOFTWARE=1 QSG_RENDER_LOOP=basic QT_QPA_PLATFORMTHEME=kde
mkdir -p -m700 $XDG_RUNTIME_DIR; Xvfb :9 -screen 0 1600x1100x24 +extension GLX >/dev/null 2>&1 & sleep 2
eval $(dbus-launch --sh-syntax)
kpackagetool6 --type KSysguard/SensorFace --install /w/package >/dev/null 2>&1
mkdir -p ~/.local/share/plasma-systemmonitor; cp /w/page/SuperStats.page ~/.local/share/plasma-systemmonitor/
ksystemstats >/dev/null 2>&1 & sleep 3
for p in SuperStats "Visão geral"; do
  plasma-systemmonitor --page-name "$p" >/dev/null 2>&1 & P=$!
  sleep 45; a=$(awk '{print $14+$15}' /proc/$P/stat); sleep 10; b=$(awk '{print $14+$15}' /proc/$P/stat)
  echo "$p: $(( (b-a)*10/$(getconf CLK_TCK) ))% de um núcleo"; kill $P; sleep 4
done
