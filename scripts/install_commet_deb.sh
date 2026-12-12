#!/bin/bash
# Commet (https://commet.chat/), a Matrix client, from its GitHub releases: no apt repository or PPA has it.
# This installs the newest release's .deb for Ubuntu 24.04, which runs on 26.04 too, so there's no version to bump.
# The .deb is checked against the SHA-256 that GitHub's release record gives for it (GitHub computes it when the
# file is uploaded), and against its signature by Commet's key
#
# Usage: install_commet_deb.sh                download, verify and install
#        install_commet_deb.sh --verify-only  download and verify only (tests/commet.sh)

set -e

export DEBIAN_FRONTEND="noninteractive"
COMMET_RELEASE_API_URL="https://api.github.com/repos/commetchat/commet/releases/latest"
# The 24.04 .deb, on both releases: its program needs glibc 2.39 at most, and its Depends are in both.
# Commet's other Linux builds don't fit: its 22.04 .deb wants libmpv1, which neither release has,
# and its portable tarball needs glibc 2.43, which 24.04 doesn't have
COMMET_PACKAGE_FILE="commet-ubuntu-24.04-x64.deb"
# Commet's key for its releases, which its README gives ("PGP Public Key to verify executables"), and its fingerprint.
# The key comes from the same GitHub repository as the release and its SHA-256,
# so the fingerprint pinned here is what vouches for it: a new key needs its fingerprint here.
# This key replaced one GnuPG couldn't read on 2026-10-28 (commetchat/commet#1100); it signs v0.5.1 and later
COMMET_KEY_URL="https://raw.githubusercontent.com/commetchat/commet/main/README.md"
COMMET_KEY_FINGERPRINT="0AF0C676431921C2B6F0778701BEAC3768B41195"

# --verify-only stops after the checks, before anything is installed, so it needs no root.
# tests/commet.sh runs it that way, so the monthly check fetches and checks the very file this script installs
COMMET_VERIFY_ONLY="no"
if [ $# -eq 1 ] && [ "$1" == "--verify-only" ]; then
  COMMET_VERIFY_ONLY="yes"
elif [ $# -ne 0 ]; then
  echo "usage: ${0##*/} [--verify-only]" >&2
  exit 1
fi

# jq reads GitHub's release record, which is JSON, and gnupg is for gpg, which turns the key into the binary form
# gpgv reads. --verify-only installs no packages, since it runs without root, so it only checks that the tools are there
if [ "${COMMET_VERIFY_ONLY}" == "no" ]; then
  apt-get update
  apt-get install -y jq wget gnupg gpgv
fi
for COMMET_TOOL in jq wget gpg gpgv; do
  if ! command -v "${COMMET_TOOL}" >/dev/null; then
    echo "${COMMET_TOOL} is not installed"
    exit 1
  fi
done

# Everything downloaded goes in a directory of its own, removed however this script ends, a failed check included.
# apt reads the .deb as its own user, so the directory is readable by all; the GnuPG home in it stays private.
# Nothing is left in /tmp itself, where a file from a run as another user could block a later run
COMMET_WORK_DIR=$(mktemp -d)
trap 'rm -rf "${COMMET_WORK_DIR}"' EXIT
chmod 0755 "${COMMET_WORK_DIR}"
COMMET_PACKAGE="${COMMET_WORK_DIR}/${COMMET_PACKAGE_FILE}"
COMMET_SIGNATURE="${COMMET_PACKAGE}.asc"
COMMET_KEYRING="${COMMET_WORK_DIR}/commet-key.gpg"
COMMET_GNUPG_HOME="${COMMET_WORK_DIR}/gnupg"

# The newest release's record, read once: the .deb's URL, its SHA-256 ("sha256:<hex>"), and its signature's URL.
# Its values come from GitHub, so their uses below are quoted
COMMET_RELEASE_JSON=$(wget -qO- "${COMMET_RELEASE_API_URL}")
COMMET_VERSION=$(echo "${COMMET_RELEASE_JSON}" | jq -r '.tag_name // empty')
COMMET_PACKAGE_URL=$(echo "${COMMET_RELEASE_JSON}" | jq -r --arg name "${COMMET_PACKAGE_FILE}" '.assets[] | select(.name == $name) | .browser_download_url')
COMMET_PACKAGE_SHA256=$(echo "${COMMET_RELEASE_JSON}" | jq -r --arg name "${COMMET_PACKAGE_FILE}" '.assets[] | select(.name == $name) | .digest' | sed -n 's/^sha256://p')
COMMET_SIGNATURE_URL=$(echo "${COMMET_RELEASE_JSON}" | jq -r --arg name "${COMMET_PACKAGE_FILE}.asc" '.assets[] | select(.name == $name) | .browser_download_url')
if [ -z "${COMMET_PACKAGE_URL}" ] || [ -z "${COMMET_PACKAGE_SHA256}" ] || [ -z "${COMMET_SIGNATURE_URL}" ]; then
  echo "No ${COMMET_PACKAGE_FILE} with a SHA-256 and a signature found in ${COMMET_RELEASE_API_URL} (release ${COMMET_VERSION:-not found})"
  exit 1
fi
echo "Commet ${COMMET_VERSION}: ${COMMET_PACKAGE_URL}"

# The key and the signature before the .deb: they are small, so a missing one fails first.
# The README gives the key armored, in a code block, and gpgv reads only binary keys, so gpg converts it.
# Both get a GnuPG home of their own, so neither touches root's ~/.gnupg or the desktop user's
mkdir -m 0700 "${COMMET_GNUPG_HOME}"
if ! COMMET_README=$(wget -qO- "${COMMET_KEY_URL}"); then
  echo "Could not fetch Commet's README, which gives its key, from ${COMMET_KEY_URL}"
  exit 1
fi
COMMET_KEY=$(echo "${COMMET_README}" | sed -n '/-----BEGIN PGP PUBLIC KEY BLOCK-----/,/-----END PGP PUBLIC KEY BLOCK-----/p')
if [ -z "${COMMET_KEY}" ] || ! echo "${COMMET_KEY}" | gpg --homedir "${COMMET_GNUPG_HOME}" --batch --dearmor > "${COMMET_KEYRING}"; then
  echo "${COMMET_KEY_URL} gave no OpenPGP key"
  exit 1
fi
if ! wget -q "${COMMET_SIGNATURE_URL}" -O "${COMMET_SIGNATURE}"; then
  echo "Could not fetch the signature of ${COMMET_PACKAGE_FILE} from ${COMMET_SIGNATURE_URL}"
  exit 1
fi

wget "${COMMET_PACKAGE_URL}" -O "${COMMET_PACKAGE}"
echo "${COMMET_PACKAGE_SHA256}  ${COMMET_PACKAGE}" | sha256sum -c

# gpgv accepts a signature by ANY key in the keyring, and exits 0 for one made by an expired or revoked key.
# So also require GOODSIG (absent in those cases),
# and that every VALIDSIG names the pinned key in its last field (the primary key's), as install_palemoon.sh does
if ! COMMET_GPGV_STATUS=$(gpgv --homedir "${COMMET_GNUPG_HOME}" --keyring "${COMMET_KEYRING}" --status-fd 1 \
  "${COMMET_SIGNATURE}" "${COMMET_PACKAGE}"); then
  echo "gpgv rejected the signature on ${COMMET_PACKAGE_FILE}"
  exit 1
fi
if ! echo "${COMMET_GPGV_STATUS}" | grep -q '^\[GNUPG:\] GOODSIG '; then
  echo "No good signature on ${COMMET_PACKAGE_FILE}: gpgv's lines above say why"
  exit 1
fi
COMMET_SIGNER=$(echo "${COMMET_GPGV_STATUS}" | awk '$2 == "VALIDSIG" { print $NF }' | sort -u)
if [ "${COMMET_SIGNER}" != "${COMMET_KEY_FINGERPRINT}" ]; then
  echo "${COMMET_PACKAGE_FILE} is signed by ${COMMET_SIGNER:-an unknown key}, not by Commet's key ${COMMET_KEY_FINGERPRINT}"
  exit 1
fi
echo "Good signature on ${COMMET_PACKAGE_FILE} by Commet's key ${COMMET_KEY_FINGERPRINT}"

if [ "${COMMET_VERIFY_ONLY}" == "yes" ]; then
  exit 0
fi

# apt-get (not dpkg -i) resolves the package's dependencies, libmpv and keybinder, before installing.
# The package doesn't name WebKitGTK, which its program links too, so it's named here.
# Without their Recommends, which would add the desktop portal service (with FUSE), GStreamer's GL and X plugins,
# ffmpeg and yt-dlp, and on 24.04 video drivers: Commet runs without them
apt-get install -y --no-install-recommends "${COMMET_PACKAGE}" libwebkit2gtk-4.1-0

# Commet builds its .deb as GitHub's build user (runner, UID and GID 1001), so the package names that user
# as its files' owner, and dpkg installs them that way. A desktop account with UID 1001 could change them,
# so every path the package installed goes to root
dpkg -L commet | xargs -d '\n' chown -h root:root
