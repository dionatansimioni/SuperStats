#!/bin/sh
# Gera em dist/ os dois arquivos da loja e o pacote de teste.
set -e
cd "$(dirname "$0")"
VERSION=$(python3 -c 'import json;print(json.load(open("package/metadata.json"))["KPlugin"]["Version"])')
mkdir -p dist
rm -f dist/superstats-face-*.tar.gz
tar -czf "dist/superstats-face-$VERSION.tar.gz" -C package metadata.json contents LICENSE
cp page/SuperStats.page dist/
# Pacote completo para testar em outro computador, com o instalador.
tar --owner=0 --group=0 --transform 's,^,SuperStats/,' -czf dist/superstats-teste.tar.gz \
    install.sh uninstall.sh package page README.md LICENSE
ls -l dist
