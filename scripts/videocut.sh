#!/bin/bash

bailmsg()
{
  xmessage "$1" &
  exit 1
}

# The package's command is videocut (/usr/bin/videocut -> /opt/videocut/VideoCut.py) in every build the PPA has:
# with VideoCut, the check below never found it, so even a good install ended in "not found!"
BINARY="videocut"

# Most of the menu's apps aren't in the image, so this launcher installs its app when it's missing
MISSING="no"
which ${BINARY} >/dev/null || MISSING="yes"

if [ "${MISSING}" = "yes" ]; then
  OSV=`grep VERSION_ID /etc/os-release | cut -d\" -f2`
  # The PPA builds 3.2.3 for 24.04 and 26.04, added there by hand (no software-properties-common)
  case "${OSV}" in
    '20.04') SOURCE="/app/scripts/install_videocut_ppa.sh" ;;
    '22.04') SOURCE="/app/scripts/install_videocut_ppa.sh" ;;
    '24.04') SOURCE="/app/scripts/install_videocut_ppa_direct.sh" ;;
    '26.04') SOURCE="/app/scripts/install_videocut_ppa_direct.sh" ;;
          *) bailmsg "${BINARY} is not supported in Ubuntu ${OSV}" ;;
  esac

  xterm -T InstallVideoCut -g 100x30 -e sudo ${SOURCE}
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
