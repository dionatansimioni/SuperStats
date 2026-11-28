# Uso (dentro do contêiner): screenshot.sh dark|light LARGURAxALTURA saida.png
export XDG_RUNTIME_DIR=/tmp/rt DISPLAY=:9 LANG=pt_BR.UTF-8 LANGUAGE=pt_BR LIBGL_ALWAYS_SOFTWARE=1 QSG_RENDER_LOOP=basic QT_FORCE_STDERR_LOGGING=1 QT_QPA_PLATFORMTHEME=kde
mkdir -p -m700 $XDG_RUNTIME_DIR
W=${2%x*}; H=${2#*x}
Xvfb :9 -screen 0 ${W}x${H}x24 +extension GLX >/dev/null 2>&1 &
sleep 2
eval $(dbus-launch --sh-syntax)
kpackagetool6 --type KSysguard/SensorFace --install /w/package >&2
mkdir -p ~/.local/share/plasma-systemmonitor ~/.config
cp /w/page/SuperStats.page ~/.local/share/plasma-systemmonitor/
rm -f ~/.config/kdeglobals
[ $1 = dark ] && cp /usr/share/color-schemes/BreezeDark.colors ~/.config/kdeglobals
if [ "$DEMO" = 1 ]; then python3 /w/dev/fake_sensors.py &
else ksystemstats >/tmp/ks.log 2>&1 &
fi
sleep 3
# Abre a janela maximizada.
mkdir -p ~/.config/openbox
sed 's|</applications>|<application class="*"><maximized>yes</maximized><decor>no</decor></application></applications>|' /etc/xdg/openbox/rc.xml > ~/.config/openbox/rc.xml
openbox >/dev/null 2>&1 &
sleep 1
plasma-systemmonitor --page-name "${PAGE:-SuperStats}" >/tmp/app.log 2>&1 &
sleep 30
# Gera carga para os mostradores terem o que mostrar.
for i in 1 2 3; do timeout 25 sh -c 'while :; do :; done' & done
sleep ${WAIT:-18}
import -window root /w/$3
grep -Ei 'qml|error|superstats' /tmp/app.log | sort | uniq -c | head -40 >&2
tail -15 /tmp/app.log >&2
grep -i superstats /tmp/ks.log >&2
exit 0
