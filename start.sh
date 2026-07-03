#!/bin/bash
set -e

# Generate a fresh D-Bus machine-id per container instead of baking a
# single static one into the image at build time.
mkdir -p /var/run/dbus
if [ ! -s /var/lib/dbus/machine-id ]; then
    dbus-uuidgen > /var/lib/dbus/machine-id
fi

mkdir -p /tmp/.X11-unix
chmod 1777 /tmp/.X11-unix

service dbus start
pulseaudio --start --system --disallow-exit --disable-shm
service xrdp start

tail -f /var/log/xrdp-sesman.log
