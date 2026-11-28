# Sessão gráfica descartável dentro do contêiner. Uso: . tests/session.sh LARGURAxALTURA
export XDG_RUNTIME_DIR=/tmp/rt DISPLAY=:9 LANG=${TEST_LANG:-pt_BR.UTF-8} LANGUAGE=${TEST_LANGUAGE:-pt_BR} LIBGL_ALWAYS_SOFTWARE=1 \
       QSG_RENDER_LOOP=basic QT_FORCE_STDERR_LOGGING=1 QT_QPA_PLATFORMTHEME=kde
mkdir -p -m700 $XDG_RUNTIME_DIR
Xvfb :9 -screen 0 ${1}x24 +extension GLX >/dev/null 2>&1 &
sleep 2
eval $(dbus-launch --sh-syntax)
mkdir -p ~/.config ~/.config/openbox ~/.local/share/plasma-systemmonitor
cp /usr/share/color-schemes/BreezeDark.colors ~/.config/kdeglobals
sed 's|</applications>|<application class="*"><maximized>yes</maximized><decor>no</decor></application></applications>|' \
    /etc/xdg/openbox/rc.xml > ~/.config/openbox/rc.xml
openbox >/dev/null 2>&1 &
kpackagetool6 --type KSysguard/SensorFace --install /w/package >/dev/null 2>&1
cp /w/page/SuperStats.page ~/.local/share/plasma-systemmonitor/
