#!/bin/bash
# Instalar, atualizar, remover e instalar o pacote da loja, com um usuário comum.
set -e
useradd -m t; cp -r /w /tmp/s; chown -R t /tmp/s
su t -c '
set -e
cd /tmp/s
face=~/.local/share/ksysguard/sensorfaces/io.github.diolinux.superstats
page=~/.local/share/plasma-systemmonitor/SuperStats.page
./install.sh; test -f $face/metadata.json; cmp page/SuperStats.page $page
echo "# alterada" >> $page; ./install.sh; grep -q alterada $page.bak
./uninstall.sh; test ! -e $face; test ! -e $page
./build-store.sh
kpackagetool6 --type KSysguard/SensorFace --install dist/superstats-face-*.tar.gz
test -f $face/contents/ui/FullRepresentation.qml
test -f $face/contents/ui/lang/es.js
./uninstall.sh
(cd dist && sha256sum -c SHA256SUMS)
tar -xzf dist/superstats-[0-9]*.tar.gz -C /tmp/s; cd /tmp/s/SuperStats; ./install.sh; cmp page/SuperStats.page $page
'
