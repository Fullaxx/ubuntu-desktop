#!/bin/bash
# Commet (https://commet.chat/), a Matrix client, from its GitHub releases: no apt repository or PPA has it.
# This installs the newest release's .deb for Ubuntu 24.04, which runs on 26.04 too, so there's no version to bump,
# checked against the SHA-256 that GitHub's release record gives for it: GitHub computes it when the file is uploaded

set -e

export DEBIAN_FRONTEND="noninteractive"
COMMET_RELEASE_API_URL="https://api.github.com/repos/commetchat/commet/releases/latest"
# The 24.04 .deb, on both releases: its program needs glibc 2.39 at most, and its Depends are in both.
# Commet's other Linux builds don't fit: its 22.04 .deb wants libmpv1, which neither release has,
# and its portable tarball needs glibc 2.43, which 24.04 doesn't have
COMMET_PACKAGE_FILE="commet-ubuntu-24.04-x64.deb"

# jq reads GitHub's release record, which is JSON
apt-get update
apt-get install -y jq wget

# The newest release's record, read once: the .deb's URL, and its SHA-256 ("sha256:<hex>").
# Its values come from GitHub, so their uses below are quoted
COMMET_RELEASE_JSON=$(wget -qO- "${COMMET_RELEASE_API_URL}")
COMMET_VERSION=$(echo "${COMMET_RELEASE_JSON}" | jq -r '.tag_name // empty')
COMMET_PACKAGE_URL=$(echo "${COMMET_RELEASE_JSON}" | jq -r --arg name "${COMMET_PACKAGE_FILE}" '.assets[] | select(.name == $name) | .browser_download_url')
COMMET_PACKAGE_SHA256=$(echo "${COMMET_RELEASE_JSON}" | jq -r --arg name "${COMMET_PACKAGE_FILE}" '.assets[] | select(.name == $name) | .digest' | sed -n 's/^sha256://p')
if [ -z "${COMMET_PACKAGE_URL}" ] || [ -z "${COMMET_PACKAGE_SHA256}" ]; then
  echo "No ${COMMET_PACKAGE_FILE} with a SHA-256 found in ${COMMET_RELEASE_API_URL} (release ${COMMET_VERSION:-not found})"
  exit 1
fi
echo "Commet ${COMMET_VERSION}: ${COMMET_PACKAGE_URL}"

cd /tmp/
wget "${COMMET_PACKAGE_URL}" -O "${COMMET_PACKAGE_FILE}"
echo "${COMMET_PACKAGE_SHA256}  ${COMMET_PACKAGE_FILE}" | sha256sum -c
# apt-get (not dpkg -i) resolves the package's dependencies, libmpv and keybinder, before installing.
# The package doesn't name WebKitGTK, which its program links too, so it's named here.
# Without their Recommends, which would add the desktop portal service (with FUSE), GStreamer's GL and X plugins,
# ffmpeg and yt-dlp, and on 24.04 video drivers: Commet runs without them
apt-get install -y --no-install-recommends "./${COMMET_PACKAGE_FILE}" libwebkit2gtk-4.1-0
rm "${COMMET_PACKAGE_FILE}"

# Commet builds its .deb as GitHub's build user (runner, UID and GID 1001), so the package names that user
# as its files' owner, and dpkg installs them that way. A desktop account with UID 1001 could change them,
# so every path the package installed goes to root
dpkg -L commet | xargs -d '\n' chown -h root:root
