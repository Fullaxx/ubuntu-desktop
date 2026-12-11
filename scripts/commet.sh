#!/bin/bash

# Commet's package puts its program here, with no command on the PATH
BINARY="/usr/lib/chat.commet.commetapp/commet"

# Most of the menu's apps aren't in the image, so this launcher installs its app when it's missing
if [ ! -x ${BINARY} ]; then
  xterm -T InstallCommet -g 100x30 -e sudo /app/scripts/install_commet_deb.sh
fi

# Check again, rather than trust the install: xterm returns 0 whatever its command did
# If the app isn't there (its install failed), say so instead of nothing happening
# exec turns this script into the app, so no shell is left waiting for it to close
if [ ! -x ${BINARY} ]; then
  xmessage "${BINARY} not found!" &
  exit 1
fi

exec ${BINARY}
