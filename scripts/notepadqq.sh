#!/bin/bash

export DEBIAN_FRONTEND="noninteractive"
BINARY="notepadqq"

# On Xfce, Qt's GTK theme plugin gives Notepadqq the desktop's own icons (Notepadqq ships none).
# Not on Openbox: its GTK settings name Yaru, which isn't installed, so the plugin would leave no icons;
# without it, Qt finds gnome-icon-theme's
EXTRA=""
if [ "${XDG_CURRENT_DESKTOP}" = "XFCE" ]; then
  EXTRA="qt5-gtk-platformtheme"
fi

# Most of the menu's apps aren't in the image, so this launcher installs its app when it's missing
MISSING="no"
which ${BINARY} >/dev/null || MISSING="yes"
# The plugin counts too where it's wanted, since Notepadqq can be there without it
[ -z "${EXTRA}" ] || dpkg -s ${EXTRA} >/dev/null 2>&1 || MISSING="yes"

if [ "${MISSING}" = "yes" ]; then
  xterm -T AptGetUpdate -g 100x30 -e sudo apt-get update
  # --no-install-recommends: Notepadqq recommends nothing itself;
  # its Qt libraries' Recommends are 40 to 80 more packages, mostly services a container doesn't run
  # (ModemManager, Avahi, geoclue, polkit, systemd)
  xterm -T AptGetInstall -g 100x30 -e sudo apt-get install -y --no-install-recommends ${BINARY} ${EXTRA}
fi

# Check again, rather than trust the install: xterm returns 0 whatever its command did
# If the app isn't there (its install failed), say so instead of nothing happening
# exec turns this script into the app, so no shell is left waiting for it to close
MISSING="no"
which ${BINARY} >/dev/null || MISSING="yes"
if [ "${MISSING}" = "no" ]; then
  # As root (the images' default desktop) Notepadqq quits unless given --allow-root,
  # and its editor, a Qt WebEngine (Chromium) page, won't start with Chromium's sandbox on:
  # "Running as root without --no-sandbox is not supported". A user desktop needs neither
  if [ "$(id -u)" = "0" ]; then
    export QTWEBENGINE_DISABLE_SANDBOX=1
    exec ${BINARY} --allow-root
  fi
  exec ${BINARY}
else
  xmessage "${BINARY} not found!" &
fi
