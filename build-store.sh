#!/bin/sh
# Gera em dist/ os dois arquivos da loja, o pacote com instalador e as somas de verificação.
set -e
cd "$(dirname "$0")"
VERSION=$(python3 -c 'import json;print(json.load(open("package/metadata.json"))["KPlugin"]["Version"])')
mkdir -p dist
rm -f dist/superstats-*.tar.gz dist/SHA256SUMS
tar -czf "dist/superstats-face-$VERSION.tar.gz" -C package metadata.json contents LICENSE
cp page/SuperStats.page dist/
# Pacote completo, com o instalador.
tar --owner=0 --group=0 --transform 's,^,SuperStats/,' -czf "dist/superstats-$VERSION.tar.gz" \
    install.sh uninstall.sh package page README.md LICENSE
(cd dist && sha256sum superstats-*.tar.gz SuperStats.page > SHA256SUMS)
ls -l dist
