FROM ubuntu:26.04
ENV DEBIAN_FRONTEND=noninteractive
RUN apt-get update && apt-get install -y plasma-systemmonitor ksystemstats kpackagetool6 \
    plasma-workspace breeze breeze-icon-theme kde-style-breeze qt6-declarative-dev-tools \
    qml6-module-qtquick-shapes xvfb xauth x11-utils xdotool imagemagick dbus-x11 fonts-noto-core \
    lm-sensors pciutils qdbus-qt6 python3-dbus python3-gi libgl1-mesa-dri libglx-mesa0 libegl-mesa0 openbox

# Dependências dos testes (camada separada para reaproveitar o cache).
RUN apt-get update && apt-get install -y qml6-module-qttest gettext locales && locale-gen pt_BR.UTF-8 es_ES.UTF-8 en_US.UTF-8
