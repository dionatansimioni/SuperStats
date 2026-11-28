# Dentro do contêiner: capturas finais (máquina fictícia em vários tamanhos).
for s in ${SIZES:-1600x1100 1920x1080 1280x720}; do
  DEMO=1 WAIT=45 timeout 150 bash /w/dev/screenshot.sh dark $s screenshots/demo-$s.png >/dev/null 2>&1
  pkill plasma-systemmo; pkill -f fake_sensors; pkill openbox; pkill Xvfb; rm -f /tmp/.X9-lock; sleep 3
done
WAIT=20 timeout 150 bash /w/dev/screenshot.sh light 1600x1100 screenshots/local/light.png >/dev/null 2>&1; exit 0
