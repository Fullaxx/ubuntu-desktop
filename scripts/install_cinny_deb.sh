#!/bin/bash
# Cinny (https://cinny.in/), a Matrix client, from its GitHub releases: no apt repository or PPA has it.
# This installs the newest release's .deb, so there's no version to bump, checked against the SHA-256
# that GitHub's release record gives for it: GitHub computes it when the file is uploaded,
# and Cinny publishes no checksum file of its own

set -e

export DEBIAN_FRONTEND="noninteractive"
CINNY_RELEASE_API_URL="https://api.github.com/repos/cinnyapp/cinny-desktop/releases/latest"
CINNY_PACKAGE_FILE="Cinny_desktop-x86_64.deb"

# jq reads GitHub's release record, which is JSON
apt-get update
apt-get install -y jq wget

# The newest release's record, read once: the .deb's URL, and its SHA-256 ("sha256:<hex>").
# Its values come from GitHub, so their uses below are quoted
CINNY_RELEASE_JSON=$(wget -qO- "${CINNY_RELEASE_API_URL}")
CINNY_VERSION=$(echo "${CINNY_RELEASE_JSON}" | jq -r '.tag_name // empty')
CINNY_PACKAGE_URL=$(echo "${CINNY_RELEASE_JSON}" | jq -r --arg name "${CINNY_PACKAGE_FILE}" '.assets[] | select(.name == $name) | .browser_download_url')
CINNY_PACKAGE_SHA256=$(echo "${CINNY_RELEASE_JSON}" | jq -r --arg name "${CINNY_PACKAGE_FILE}" '.assets[] | select(.name == $name) | .digest' | sed -n 's/^sha256://p')
if [ -z "${CINNY_PACKAGE_URL}" ] || [ -z "${CINNY_PACKAGE_SHA256}" ]; then
  echo "No ${CINNY_PACKAGE_FILE} with a SHA-256 found in ${CINNY_RELEASE_API_URL} (release ${CINNY_VERSION:-not found})"
  exit 1
fi
echo "Cinny ${CINNY_VERSION}: ${CINNY_PACKAGE_URL}"

cd /tmp/
wget "${CINNY_PACKAGE_URL}" -O "${CINNY_PACKAGE_FILE}"
echo "${CINNY_PACKAGE_SHA256}  ${CINNY_PACKAGE_FILE}" | sha256sum -c
# apt-get (not dpkg -i) resolves the package's dependencies, WebKitGTK and GTK, before installing.
# Without their Recommends, which would add the desktop portal service (with FUSE and PipeWire)
# and GStreamer's GL and X plugins: Cinny runs without them
apt-get install -y --no-install-recommends "./${CINNY_PACKAGE_FILE}"
rm "${CINNY_PACKAGE_FILE}"
