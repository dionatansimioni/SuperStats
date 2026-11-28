#!/bin/sh
# Roda um comando no contêiner de desenvolvimento, repassando a GPU NVIDIA se houver.
cd "$(dirname "$0")/.."
GPU=""
for d in /dev/nvidia0 /dev/nvidiactl /dev/nvidia-uvm; do [ -e $d ] && GPU="$GPU --device $d"; done
if command -v nvidia-smi >/dev/null; then
  ML=$(ldconfig -p | awk '/libnvidia-ml.so.1 .*x86-64/{print $NF; exit}')
  GPU="$GPU -v $(command -v nvidia-smi):/usr/bin/nvidia-smi:ro -v $(readlink -f $ML):/usr/lib/x86_64-linux-gnu/libnvidia-ml.so.1:ro"
fi
exec docker run --rm --cpus 3 --memory 2g $GPU -v "$PWD:/w" -e LANG=C.UTF-8 superstats-dev "$@"
