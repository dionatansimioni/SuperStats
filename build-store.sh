#!/bin/sh
# Gera em dist/ os dois arquivos para enviar à loja.
set -e
cd "$(dirname "$0")"
VERSION=$(python3 -c 'import json;print(json.load(open("package/metadata.json"))["KPlugin"]["Version"])')
mkdir -p dist
rm -f dist/superstats-face-*.tar.gz
tar -czf "dist/superstats-face-$VERSION.tar.gz" -C package metadata.json contents LICENSE
cp page/SuperStats.page dist/
ls -l dist
