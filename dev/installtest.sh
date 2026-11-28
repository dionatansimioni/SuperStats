# Testa instalar, reinstalar, instalar o arquivo da loja e remover, com um usuário comum.
set -e
useradd -m t; cp -r /w /tmp/s; chown -R t /tmp/s
su t -c 'cd /tmp/s && ./install.sh && ./install.sh && ./uninstall.sh && kpackagetool6 --type KSysguard/SensorFace --install dist/*.tar.gz && ls ~/.local/share/ksysguard/sensorfaces'
