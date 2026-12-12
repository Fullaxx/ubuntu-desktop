#!/bin/bash
# https://www.dropbox.com/en/install-linux

set -e

# The release to install: a newer one needs only these two lines changed.
# Dropbox's signed apt repository names the newest, with its SHA256, in its index
# (https://linux.dropbox.com/ubuntu/dists/resolute/main/binary-amd64/Packages):
# DROPBOX_PACKAGE_SHA256 is that SHA256, for the same file as the download below
DROPBOX_VERSION="2026.09.28"
DROPBOX_PACKAGE_SHA256="e9d16490e9a346a09fa7c3f9afddc2ab8c18266576d99ce72673c75122fb3ca1"

export DEBIAN_FRONTEND="noninteractive"
DROPBOX_PACKAGE_URL="https://www.dropbox.com/download?dl=packages/ubuntu/dropbox_${DROPBOX_VERSION}_amd64.deb"
DROPBOX_PACKAGE_FILE="/tmp/dropbox.deb"

apt-get update

# python3-gpg lets the dropbox command verify the signature of the Dropbox daemon it downloads,
# and its download dialog uses GTK 3 (gir1.2-gtk-3.0), which the package doesn't depend on
# (no gnupg, apt-transport-https or software-properties-common: nothing here needs them)
apt-get install -y wget python3-gpg gir1.2-gtk-3.0
# no key step: the package's postinst installs Dropbox's key as /etc/apt/keyrings/dropbox.asc
# and adds dropbox.list (signed-by, this release's suite), so later upgrades come from Dropbox's repo

wget "${DROPBOX_PACKAGE_URL}" -O "${DROPBOX_PACKAGE_FILE}"
echo "${DROPBOX_PACKAGE_SHA256} ${DROPBOX_PACKAGE_FILE}" | sha256sum -c
# apt-get (not dpkg -i) resolves the package's dependencies before installing, and fails if it can't
# (dpkg -i || apt-get install -f removed an uninstallable package and still exited 0)
apt-get install -y "${DROPBOX_PACKAGE_FILE}"
rm "${DROPBOX_PACKAGE_FILE}"
