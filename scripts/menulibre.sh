#!/bin/bash

export DEBIAN_FRONTEND="noninteractive"
BINARY="menulibre"

# MenuLibre refuses to run as root (it says so and quits), so a root desktop is told why, and how to get a user
# desktop, without the install
if [ "$(id -u)" = "0" ]; then
  xmessage "MenuLibre doesn't run as root. Run the desktop as a user to use it: docker run -e VNCUSERMAP='ubuntu/1000' ..." &
  exit 0
fi

# Most of the menu's apps aren't in the image, so this launcher installs its app when it's missing
MISSING="no"
which ${BINARY} >/dev/null || MISSING="yes"

if [ "${MISSING}" = "yes" ]; then
  xterm -T AptGetUpdate -g 100x30 -e sudo apt-get update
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
