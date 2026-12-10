#!/bin/bash
# BIGLYBT_JAVA_VERSION (25 by default) picks the OpenJDK release that BiglyBT runs on:
# 17 or later, since BiglyBT's SWT for older Java finds no WebKit on 24.04 or 26.04.
# BIGLYBT_GUI_INSTALL=1 shows the BiglyBT installer's windows, on the full JRE, instead of installing quietly.
# Both can be set with docker run -e: conf/sudo's env_keep lets them through sudo

set -e

BIGLYBT_JAVA_VERSION=${BIGLYBT_JAVA_VERSION:-25}
DEBIAN_FRONTEND="noninteractive"
BIGLYBT_LOCAL_INSTALLER="/app/installer/BiglyBT_Installer.sh"
BIGLYBT_INSTALLER="/tmp/BiglyBT_Installer.sh"

if [ "${BIGLYBT_GUI_INSTALL}" == "1" ]; then
  BIGLYBT_JAVA_PACKAGE="openjdk-${BIGLYBT_JAVA_VERSION}-jre"
  unset BIGLYBT_INSTALLER_QUIET_FLAG
else
  BIGLYBT_JAVA_PACKAGE="openjdk-${BIGLYBT_JAVA_VERSION}-jre-headless"
  BIGLYBT_INSTALLER_QUIET_FLAG="-q"
fi

# Install java, and WebKitGTK for BiglyBT's browser views:
# its SWT loads libwebkit2gtk-4.1-0, which has the same name on 24.04 and 26.04
# (the WebDriver package that used to pull it in is named differently on each)
apt-get update
apt-get install -y --no-install-recommends ${BIGLYBT_JAVA_PACKAGE} libwebkit2gtk-4.1-0
if grep -q '^assistive_technologies' /etc/java-${BIGLYBT_JAVA_VERSION}-openjdk/accessibility.properties; then
  sed -e 's/^assistive_technologies/#assistive_technologies/' -i /etc/java-${BIGLYBT_JAVA_VERSION}-openjdk/accessibility.properties
fi

# Download BiglyBT (if not provided locally)
if [ -x ${BIGLYBT_LOCAL_INSTALLER} ]; then
  echo "Installing ${BIGLYBT_LOCAL_INSTALLER} ..."
  install -v -m 0755 ${BIGLYBT_LOCAL_INSTALLER} ${BIGLYBT_INSTALLER}
else
  wget https://files.biglybt.com/installer/BiglyBT_Installer.sh -O ${BIGLYBT_INSTALLER}
  chmod +x ${BIGLYBT_INSTALLER}
fi

# Install BiglyBT
chown ${SUDO_UID}:${SUDO_GID} /opt
sudo -u ${SUDO_USER} app_java_home="/usr/lib/jvm/java-${BIGLYBT_JAVA_VERSION}-openjdk-amd64/" ${BIGLYBT_INSTALLER} ${BIGLYBT_INSTALLER_QUIET_FLAG} -dir /opt/biglybt
rm ${BIGLYBT_INSTALLER}
chown -R ${SUDO_UID}:${SUDO_GID} /opt/biglybt
