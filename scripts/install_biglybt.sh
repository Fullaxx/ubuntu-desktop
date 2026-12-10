#!/bin/bash

set -e

BBTJAVAVERS=${BBTJAVAVERS:-25}
DEBIAN_FRONTEND="noninteractive"
BBTLOCALINSTALLER="/app/installer/BiglyBT_Installer.sh"
BBTINSTSCR="/tmp/BiglyBT_Installer.sh"

if [ "${BBTGUIINSTALL}" == "1" ]; then
  OPENJDKPKG="openjdk-${BBTJAVAVERS}-jre"
  unset BBTQUIET
else
  OPENJDKPKG="openjdk-${BBTJAVAVERS}-jre-headless"
  BBTQUIET="-q"
fi

# Install java, and WebKitGTK for BiglyBT's browser views:
# its SWT loads libwebkit2gtk-4.1-0, which has the same name on 24.04 and 26.04
# (the WebDriver package that used to pull it in is named differently on each)
apt-get update
apt-get install -y --no-install-recommends ${OPENJDKPKG} libwebkit2gtk-4.1-0
if grep -q '^assistive_technologies' /etc/java-${BBTJAVAVERS}-openjdk/accessibility.properties; then
  sed -e 's/^assistive_technologies/#assistive_technologies/' -i /etc/java-${BBTJAVAVERS}-openjdk/accessibility.properties
fi

# Download BiglyBT (if not provided locally)
if [ -x ${BBTLOCALINSTALLER} ]; then
  echo "Installing ${BBTLOCALINSTALLER} ..."
  install -v -m 0755 ${BBTLOCALINSTALLER} ${BBTINSTSCR}
else
  wget https://files.biglybt.com/installer/BiglyBT_Installer.sh -O ${BBTINSTSCR}
  chmod +x ${BBTINSTSCR}
fi

# Install BiglyBT
chown ${SUDO_UID}:${SUDO_GID} /opt
sudo -u ${SUDO_USER} app_java_home="/usr/lib/jvm/java-${BBTJAVAVERS}-openjdk-amd64/" ${BBTINSTSCR} ${BBTQUIET} -dir /opt/biglybt
rm ${BBTINSTSCR}
chown -R ${SUDO_UID}:${SUDO_GID} /opt/biglybt
