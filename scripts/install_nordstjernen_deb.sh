#!/bin/bash

set -e

# The release to install: a newer one needs only these two lines changed.
# NORDSTJERNEN_PACKAGE_SHA256 is the sha256 digest GitHub lists for that release's ubuntu26.04 .deb,
# also in the release's SHA256SUMS
NORDSTJERNEN_VERSION="1.0.55"
NORDSTJERNEN_PACKAGE_SHA256="244f1c046673f5e4cab94049528ee36f12d7aa58dc9be9f35974b27f10ab8dbc"

bailmsg()
{
  xmessage "$1" &
  exit 1
}

export DEBIAN_FRONTEND="noninteractive"
OSV=`grep VERSION_ID /etc/os-release | cut -d\" -f2`
NORDSTJERNEN_PACKAGE_FILE="/tmp/nordstjernen.deb"

# Nordstjernen has no PPA or apt repository, only the .deb files in its GitHub releases
# (https://github.com/nordstjernen-web/nordstjernen-sol-browser/releases), and none for 24.04 since 1.0.44.
# The URL names the .deb as the releases do now: that naming has changed twice before,
# so a release that names it differently needs the URL changed too
case "${OSV}" in
  '26.04') NORDSTJERNEN_PACKAGE_URL="https://github.com/nordstjernen-web/nordstjernen-sol-browser/releases/download/${NORDSTJERNEN_VERSION}/nordstjernen_${NORDSTJERNEN_VERSION}_ubuntu26.04_amd64.deb" ;;
        *) bailmsg "Ubuntu ${OSV} not supported!"
esac

wget ${NORDSTJERNEN_PACKAGE_URL} -O ${NORDSTJERNEN_PACKAGE_FILE}
echo "${NORDSTJERNEN_PACKAGE_SHA256} ${NORDSTJERNEN_PACKAGE_FILE}" | sha256sum -c
# apt-get (not dpkg -i) resolves the package's dependencies before installing, and fails if it can't
# (dpkg -i || apt-get install -f removed an uninstallable package and still exited 0)
apt-get update
apt-get install -y ${NORDSTJERNEN_PACKAGE_FILE}
rm ${NORDSTJERNEN_PACKAGE_FILE}
