#!/bin/bash

export DEBIAN_FRONTEND="noninteractive"
BINARY="file-roller"

# Most of the menu's apps aren't in the image, so this launcher installs its app when it's missing
MISSING="no"
which ${BINARY} >/dev/null || MISSING="yes"

if [ "${MISSING}" = "yes" ]; then
  xterm -T AptGetUpdate -g 100x30 -e sudo apt-get update
  # File Roller opens .rar archives by itself (through libarchive), so it needs no extra package
  xterm -T AptGetInstall -g 100x30 -e sudo apt-get install -y ${BINARY}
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
