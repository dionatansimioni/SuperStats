# Dentro do contêiner: CPU e memória em regime, com sensores simulados (ou REAL=1).
# Renderização por software: serve para comparar versões, não para prever o custo com GPU.
. /w/tests/session.sh 1600x1100
if [ "$REAL" = 1 ]; then ksystemstats >/dev/null 2>&1 &
else python3 /w/dev/fake_sensors.py >/dev/null 2>&1 &
fi
sleep 3
plasma-systemmonitor --page-name SuperStats >/dev/null 2>&1 & P=$!
sleep 45
ticks() { awk '{print $14+$15}' /proc/$P/stat; }
for round in 1 2 3; do
  a=$(ticks); sleep 20; b=$(ticks)
  echo "medida $round: $(( (b-a)*100/(20*$(getconf CLK_TCK)) ))% de um núcleo, $(( $(awk '/VmRSS/{print $2}' /proc/$P/status)/1024 )) MiB"
done
