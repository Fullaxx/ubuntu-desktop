#!/bin/bash

export DEBIAN_FRONTEND="noninteractive"
BINARY="xarchiver"

# Most of the menu's apps aren't in the image, so this launcher installs its app when it's missing
MISSING="no"
which ${BINARY} >/dev/null || MISSING="yes"
# The RAR codec counts too, since another install can bring Xarchiver without it (XFE's does on 24.04)
[ -e /usr/lib/7zip/Codecs/Rar.so ] || MISSING="yes"

if [ "${MISSING}" = "yes" ]; then
  xterm -T AptGetUpdate -g 100x30 -e sudo apt-get update
  # 7zip-rar: 7-Zip's RAR codec (from multiverse, which Ubuntu's images enable);
  # Xarchiver opens .rar archives through 7-Zip
  xterm -T AptGetInstall -g 100x30 -e sudo apt-get install -y ${BINARY} 7zip-rar
fi

# Check again, rather than trust the install: xterm returns 0 whatever its command did
# If the app isn't there (its install failed), say so instead of nothing happening
# exec turns this script into the app, so no shell is left waiting for it to close
MISSING="no"
which ${BINARY} >/dev/null || MISSING="yes"
if [ "${MISSING}" = "yes" ]; then
  xmessage "${BINARY} not found!" &
  exit 1
fi

exec ${BINARY}
