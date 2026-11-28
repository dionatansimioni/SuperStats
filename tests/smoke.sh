#!/bin/bash
# A página precisa carregar, desenhar os ponteiros e não gerar erro de QML.
# Um laço de layout não aparece no log: a tela fica presa no ícone de carregamento.
size=$1
. /w/tests/session.sh $size
python3 /w/dev/fake_sensors.py & sleep 2
plasma-systemmonitor --page-name SuperStats >/tmp/app.log 2>&1 &
app=$!
# Pixels da cor do ponteiro no tema escuro: só existem com a página desenhada.
needle=0
for attempt in $(seq 1 30); do
    sleep 3
    import -window root /tmp/screen.png
    needle=$(convert /tmp/screen.png -fill black +opaque '#ff5964' -fill white -opaque '#ff5964' \
             -format '%[fx:int(mean*w*h)]' info:)
    [ "$needle" -gt 500 ] && break
done
mkdir -p /w/screenshots/local; cp /tmp/screen.png /w/screenshots/local/smoke-$size.png
status=0
kill -0 $app 2>/dev/null || { echo "o aplicativo encerrou"; status=1; }
[ "$needle" -gt 500 ] || { echo "a página não terminou de carregar ($needle px)"; status=1; }
if grep -E 'superstats.*\.qml' /tmp/app.log | grep -v '^Successfully'; then status=1; fi

if [ "$2" = memory ] && [ $status = 0 ]; then
    rss() { awk '/VmRSS/{print $2}' /proc/$app/status; }
    sleep 60; before=$(rss); sleep ${MEMORY_SECONDS:-180}; after=$(rss)
    grown=$(( (after - before) / 1024 ))
    echo "memória: $((before/1024)) MiB -> $((after/1024)) MiB em ${MEMORY_SECONDS:-180} s"
    [ $grown -le ${MEMORY_LIMIT_MIB:-20} ] || { echo "possível vazamento: +$grown MiB"; status=1; }
fi
exit $status
