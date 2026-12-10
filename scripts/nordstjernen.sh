#!/bin/bash

BINARY="nordstjernen"

# Most of the menu's apps aren't in the image, so this launcher installs its app when it's missing
MISSING="no"
which ${BINARY} >/dev/null || MISSING="yes"

if [ "${MISSING}" = "yes" ]; then
  xterm -T InstallNordstjernen -g 100x30 -e sudo /app/scripts/install_nordstjernen_deb.sh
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

# Its sandbox lets it read the X cookie only from $XAUTHORITY, which the session doesn't set:
# the cookie is in ~/.Xauthority, Xlib's default. Without this a user desktop's start fails
# ("Authorization required"). Root gets in anyway, since the session's autostart admits root (xhost)
if [ -z "${XAUTHORITY}" ] && [ -f "${HOME}/.Xauthority" ]; then
  export XAUTHORITY="${HOME}/.Xauthority"
fi

# As root (the images' default desktop) Nordstjernen quits ("nordstjernen: refusing to run as root")
# unless NS_ALLOW_ROOT=1. That lifts the refusal only: its sandbox (Landlock and seccomp) stays on.
# A user desktop doesn't need it
if [ "$(id -u)" = "0" ]; then
  export NS_ALLOW_ROOT=1
fi
exec ${BINARY}
