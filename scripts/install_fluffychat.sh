#!/bin/bash
# FluffyChat (https://fluffychat.im/), a Matrix client, from its GitHub releases: no apt repository or PPA has it,
# and its own Linux packages are a Flatpak and a Snap, which a container can't run.
# This installs the newest release's Linux bundle into /opt/fluffychat, so there's no version to bump,
# checked against the SHA-256 that GitHub's release record gives for it: GitHub computes it when the file is uploaded,
# and FluffyChat publishes no checksum file of its own

set -e

bailmsg()
{
  xmessage "$1" &
  exit 1
}

export DEBIAN_FRONTEND="noninteractive"
OSV=$(grep VERSION_ID /etc/os-release | cut -d\" -f2)
FLUFFYCHAT_RELEASE_API_URL="https://api.github.com/repos/krille-chan/fluffychat/releases/latest"
FLUFFYCHAT_TARBALL="fluffychat-linux-x64.tar.gz"
FLUFFYCHAT_DIR="/opt/fluffychat"

# The bundle needs glibc 2.43, which 26.04 has: its LiveKit plugin (for calls) takes log10f and sqrtf from it,
# and the program loads every plugin when it starts. 24.04 has glibc 2.39, where it can't start
case "${OSV}" in
  '26.04') ;;
        *) bailmsg "Ubuntu ${OSV} not supported!" ;;
esac

# jq reads GitHub's release record, which is JSON
apt-get update
apt-get install -y jq wget
# The libraries the bundle doesn't carry: GTK 3 for its window, WebKitGTK for its web view plugin,
# libsecret for its keyring plugin, and libmpv, which its audio player loads as the window opens
# (without libmpv the window stays empty).
# Without their Recommends, which would add the desktop portal service (with FUSE),
# GStreamer's GL and X plugins, SDL, ffmpeg and yt-dlp: FluffyChat runs without them
apt-get install -y --no-install-recommends libgtk-3-0t64 libwebkit2gtk-4.1-0 libsecret-1-0 libmpv2

# The newest release's record, read once: the tarball's URL, and its SHA-256 ("sha256:<hex>").
# Its values come from GitHub, so their uses below are quoted
FLUFFYCHAT_RELEASE_JSON=$(wget -qO- "${FLUFFYCHAT_RELEASE_API_URL}")
FLUFFYCHAT_VERSION=$(echo "${FLUFFYCHAT_RELEASE_JSON}" | jq -r '.tag_name // empty')
FLUFFYCHAT_TARBALL_URL=$(echo "${FLUFFYCHAT_RELEASE_JSON}" | jq -r --arg name "${FLUFFYCHAT_TARBALL}" '.assets[] | select(.name == $name) | .browser_download_url')
FLUFFYCHAT_TARBALL_SHA256=$(echo "${FLUFFYCHAT_RELEASE_JSON}" | jq -r --arg name "${FLUFFYCHAT_TARBALL}" '.assets[] | select(.name == $name) | .digest' | sed -n 's/^sha256://p')
if [ -z "${FLUFFYCHAT_TARBALL_URL}" ] || [ -z "${FLUFFYCHAT_TARBALL_SHA256}" ]; then
  echo "No ${FLUFFYCHAT_TARBALL} with a SHA-256 found in ${FLUFFYCHAT_RELEASE_API_URL} (release ${FLUFFYCHAT_VERSION:-not found})"
  exit 1
fi
echo "FluffyChat ${FLUFFYCHAT_VERSION}: ${FLUFFYCHAT_TARBALL_URL}"

cd /tmp/
wget "${FLUFFYCHAT_TARBALL_URL}" -O "${FLUFFYCHAT_TARBALL}"
echo "${FLUFFYCHAT_TARBALL_SHA256}  ${FLUFFYCHAT_TARBALL}" | sha256sum -c
# The tarball's files (fluffychat, lib/ and data/, at its top) belong to GitHub's build user, UID 1001,
# which can be a desktop user's UID here: --no-same-owner gives them to root
mkdir -p "${FLUFFYCHAT_DIR}"
tar xzf "${FLUFFYCHAT_TARBALL}" -C "${FLUFFYCHAT_DIR}" --no-same-owner
rm "${FLUFFYCHAT_TARBALL}"

# On the PATH, where software that apt doesn't manage goes, so the launcher (or a terminal) finds it by name.
# The program finds its lib/ and data/ from its real path, which the link doesn't change
ln -sf "${FLUFFYCHAT_DIR}/fluffychat" /usr/local/bin/fluffychat
