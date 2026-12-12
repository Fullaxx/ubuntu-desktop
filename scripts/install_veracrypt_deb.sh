#!/bin/bash

set -e

# The release to install: a newer one needs only these four lines changed.
# Each SHA256 is the sha256 digest GitHub lists for that release's .deb for one Ubuntu release,
# also in VeraCrypt's signed veracrypt-<version>-sha256sum.txt
VERACRYPT_VERSION="1.26.31"
VERACRYPT_UBUNTU_22_04_PACKAGE_SHA256="8f67abcf18f5bbc58299cd0e564d90020895764721069890e9d90001e7044790"
VERACRYPT_UBUNTU_24_04_PACKAGE_SHA256="3892504464054312b255698e1034e6374315a9cd8046006fde046830995466c6"
VERACRYPT_UBUNTU_26_04_PACKAGE_SHA256="54a8f210d3e698f3928973c58743308ca451a8d4909daea592077124927f1c50"

bailmsg()
{
  xmessage "$1" &
  exit 1
}

export DEBIAN_FRONTEND="noninteractive"
OSV=`grep VERSION_ID /etc/os-release | cut -d\" -f2`
VERACRYPT_PACKAGE_FILE="/tmp/veracrypt.deb"

# VeraCrypt's GitHub releases (linked from https://www.veracrypt.fr/en/Downloads.html)
# have a .deb for each of these Ubuntu releases.
# 18.04 to 21.10, which took 1.25.9 from Launchpad, are left out:
# no image built from these scripts runs them, and pinning them would take a second version and four more SHAs
case "${OSV}" in
  '22.04') VERACRYPT_PACKAGE_SHA256="${VERACRYPT_UBUNTU_22_04_PACKAGE_SHA256}" ;;
  '24.04') VERACRYPT_PACKAGE_SHA256="${VERACRYPT_UBUNTU_24_04_PACKAGE_SHA256}" ;;
  '26.04') VERACRYPT_PACKAGE_SHA256="${VERACRYPT_UBUNTU_26_04_PACKAGE_SHA256}" ;;
        *) bailmsg "Ubuntu ${OSV} not supported!"
esac
VERACRYPT_PACKAGE_URL="https://github.com/veracrypt/VeraCrypt/releases/download/VeraCrypt_${VERACRYPT_VERSION}/veracrypt-${VERACRYPT_VERSION}-Ubuntu-${OSV}-amd64.deb"

wget "${VERACRYPT_PACKAGE_URL}" -O "${VERACRYPT_PACKAGE_FILE}"
echo "${VERACRYPT_PACKAGE_SHA256} ${VERACRYPT_PACKAGE_FILE}" | sha256sum -c
# apt-get (not dpkg -i) resolves the package's dependencies before installing, and fails if it can't
# (dpkg -i || apt-get install -f removed an uninstallable package and still exited 0)
apt-get update
apt-get install -y "${VERACRYPT_PACKAGE_FILE}"
rm "${VERACRYPT_PACKAGE_FILE}"
