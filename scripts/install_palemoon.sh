#!/bin/bash
# Pale Moon's GTK3 build for Linux, from www.palemoon.org: the newest release, which its download page names,
# checked against the SHA-256 that page lists for it. linux.palemoon.org, which this used to read,
# no longer exists (it stopped resolving by 2026-12); www.palemoon.org serves the Linux builds through download.php

set -e

export DEBIAN_FRONTEND="noninteractive"
PALEMOON_DOWNLOAD_PAGE_URL="https://www.palemoon.org/download.shtml"
PALEMOON_TARBALL="/tmp/palemoon.tar.xz"

apt-get update
apt-get install -y curl wget libdbus-glib-1-2 libgtk-3-0t64 libnss3 yaru-theme-icon xz-utils libasound2t64

# The page, read once, over https. Its checksums are in a block that starts "Hashes for release <version>",
# with each file's name on one line and its SHA-256 on the next
PALEMOON_DOWNLOAD_PAGE=$(curl -fsSL "${PALEMOON_DOWNLOAD_PAGE_URL}")
PALEMOON_VERSION=$(echo "${PALEMOON_DOWNLOAD_PAGE}" | grep -o -E 'Hashes for release [0-9][0-9.]*' | head -1 | awk '{print $4}')
PALEMOON_TARBALL_NAME="palemoon-${PALEMOON_VERSION}.linux-x86_64-gtk3.tar.xz"
PALEMOON_TARBALL_SHA256=$(echo "${PALEMOON_DOWNLOAD_PAGE}" | grep -A 1 -F "${PALEMOON_TARBALL_NAME}" | grep -o -E '[0-9a-f]{64}' | head -1)
if [ -z "${PALEMOON_VERSION}" ] || [ -z "${PALEMOON_TARBALL_SHA256}" ]; then
  echo "No release, or no SHA-256 for its GTK3 tarball, on ${PALEMOON_DOWNLOAD_PAGE_URL}: the page has changed"
  exit 1
fi
echo "Pale Moon ${PALEMOON_VERSION}: ${PALEMOON_TARBALL_NAME} (SHA-256 ${PALEMOON_TARBALL_SHA256})"

# The site's own download link, which redirects to a mirror's copy of the newest GTK3 tarball: the US mirror,
# then the EU one. Should a new release come out between the page and the download, the check fails
PALEMOON_DOWNLOADED="no"
for PALEMOON_MIRROR in us eu; do
  PALEMOON_TARBALL_URL="https://www.palemoon.org/download.php?mirror=${PALEMOON_MIRROR}&bits=64&type=linuxgtk3"
  if wget "${PALEMOON_TARBALL_URL}" -O "${PALEMOON_TARBALL}"; then
    PALEMOON_DOWNLOADED="yes"
    break
  fi
done
if [ "${PALEMOON_DOWNLOADED}" != "yes" ]; then
  echo "Neither of Pale Moon's mirrors gave ${PALEMOON_TARBALL_NAME}"
  exit 1
fi
echo "${PALEMOON_TARBALL_SHA256}  ${PALEMOON_TARBALL}" | sha256sum -c

tar xf "${PALEMOON_TARBALL}" -C /opt/
ln -sf /opt/palemoon/palemoon /usr/bin/palemoon
# The tree goes to the desktop user who ran this through sudo (root otherwise):
# Pale Moon's own updater (/opt/palemoon/updater) replaces its files in place
chown -R "${SUDO_UID:-0}:${SUDO_GID:-0}" /opt/palemoon
rm "${PALEMOON_TARBALL}"

#If you want Pale Moon to use the dictionaries from hunspell, run the following:
#rm -r /opt/palemoon/dictionaries
#ln -s /usr/share/hunspell /opt/palemoon/dictionaries
