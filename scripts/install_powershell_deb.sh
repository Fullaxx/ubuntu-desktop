#!/bin/bash

set -e

# The release to install, from the LTS line (7.6 now): a newer one needs only these two lines changed.
# POWERSHELL_PACKAGE_SHA256 is the sha256 digest GitHub lists for that release's powershell-lts .deb,
# also in its release notes
POWERSHELL_VERSION="7.6.11"
POWERSHELL_PACKAGE_SHA256="c57a571e6a72883d7cc17e2f9309350a5e93df5237768438b99845bf317039d6"

bailmsg()
{
  xmessage "$1" &
  exit 1
}

export DEBIAN_FRONTEND="noninteractive"
# The URL names the LTS package, powershell-lts. A release outside the LTS line (such as 7.7) has only
# powershell_<version>, so moving to one needs the URL's package name changed too
POWERSHELL_PACKAGE_URL="https://github.com/PowerShell/PowerShell/releases/download/v${POWERSHELL_VERSION}/powershell-lts_${POWERSHELL_VERSION}-1.deb_amd64.deb"
POWERSHELL_PACKAGE_FILE="/tmp/powershell.deb"

wget ${POWERSHELL_PACKAGE_URL} -O ${POWERSHELL_PACKAGE_FILE}
echo "${POWERSHELL_PACKAGE_SHA256} ${POWERSHELL_PACKAGE_FILE}" | sha256sum -c
# apt-get (not dpkg -i) resolves the package's dependencies before installing, and fails if it can't
# (dpkg -i || apt-get install -f removed an uninstallable package and still exited 0)
apt-get update
apt-get install -y ${POWERSHELL_PACKAGE_FILE}
rm ${POWERSHELL_PACKAGE_FILE}
