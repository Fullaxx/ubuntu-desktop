#!/bin/bash

BINARY="/opt/biglybt/biglybt"

if [ ! -x ${BINARY} ]; then
  xterm -T InstallBiglyBT -g 100x30 -e sudo /app/scripts/install_biglybt.sh
fi

# If the app isn't there (its install failed), say so instead of nothing happening
if [ ! -x ${BINARY} ]; then
  xmessage "${BINARY} not found!" &
  exit 1
fi

${BINARY} >>/opt/biglybt/biglybt.log 2>&1 &
