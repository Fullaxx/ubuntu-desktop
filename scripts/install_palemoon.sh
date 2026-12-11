#!/bin/bash
# Pale Moon's GTK3 build for Linux, from www.palemoon.org: the newest release, which its download page names,
# checked against the SHA-256 that page lists for it and against its signature by Pale Moon's Linux key.
# linux.palemoon.org, which this used to read,
# no longer exists (it stopped resolving by 2026-12); www.palemoon.org serves the Linux builds through download.php
#
# Usage: install_palemoon.sh                download, verify and install
#        install_palemoon.sh --verify-only  download and verify only (tests/palemoon.sh)

set -e

export DEBIAN_FRONTEND="noninteractive"
PALEMOON_DOWNLOAD_PAGE_URL="https://www.palemoon.org/download.shtml"
# Pale Moon's key for its Linux builds ("Travis"), which the download page links, and its fingerprint.
# The key comes from the same site as the SHA-256,
# so the fingerprint pinned here is what vouches for it: a new key needs its fingerprint here
PALEMOON_KEY_URL="https://www.palemoon.org/0xC65285EC.asc"
PALEMOON_KEY_FINGERPRINT="439F46F42C6AE3D23CF52E70865E6C87C65285EC"
# The page's own signature link for the GTK3 tarball, which redirects to
# www.palemoon.org/pgp/<the tarball's name>.sig (only the newest release's signature is kept there)
PALEMOON_SIGNATURE_URL="https://www.palemoon.org/download.php?mirror=sig&bits=64&type=linuxgtk3"

# --verify-only stops after the checks, before anything is installed, so it needs no root.
# tests/palemoon.sh runs it that way, so the monthly check fetches and checks the very file this script installs
PALEMOON_VERIFY_ONLY="no"
if [ $# -eq 1 ] && [ "$1" == "--verify-only" ]; then
  PALEMOON_VERIFY_ONLY="yes"
elif [ $# -ne 0 ]; then
  echo "usage: ${0##*/} [--verify-only]" >&2
  exit 1
fi

# --verify-only installs no packages, since it runs without root, so it only checks that the tools are there
if [ "${PALEMOON_VERIFY_ONLY}" == "no" ]; then
  apt-get update
  # gnupg for gpg, which turns the key into the binary form gpgv reads
  apt-get install -y curl wget gnupg gpgv libdbus-glib-1-2 libgtk-3-0t64 libnss3 yaru-theme-icon xz-utils libasound2t64
fi
for PALEMOON_TOOL in curl wget gpg gpgv; do
  if ! command -v "${PALEMOON_TOOL}" >/dev/null; then
    echo "${PALEMOON_TOOL} is not installed"
    exit 1
  fi
done

# Everything downloaded goes in a directory of its own,
# removed however this script ends, a failed check included
PALEMOON_WORK_DIR=$(mktemp -d)
trap 'rm -rf "${PALEMOON_WORK_DIR}"' EXIT
PALEMOON_TARBALL="${PALEMOON_WORK_DIR}/palemoon.tar.xz"
PALEMOON_SIGNATURE="${PALEMOON_WORK_DIR}/palemoon.tar.xz.sig"
PALEMOON_KEYRING="${PALEMOON_WORK_DIR}/palemoon-linux-key.gpg"
PALEMOON_GNUPG_HOME="${PALEMOON_WORK_DIR}/gnupg"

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

# The key and the signature before the tarball: they are small, so a missing one fails first.
# gpgv reads only binary keys and the page links an armored one, so gpg converts it.
# Both get a GnuPG home of their own, so neither touches root's ~/.gnupg or the desktop user's
mkdir -m 0700 "${PALEMOON_GNUPG_HOME}"
if ! PALEMOON_KEY=$(curl -fsSL "${PALEMOON_KEY_URL}"); then
  echo "Could not fetch Pale Moon's Linux key from ${PALEMOON_KEY_URL}"
  exit 1
fi
if ! echo "${PALEMOON_KEY}" | gpg --homedir "${PALEMOON_GNUPG_HOME}" --batch --dearmor > "${PALEMOON_KEYRING}"; then
  echo "${PALEMOON_KEY_URL} gave no OpenPGP key"
  exit 1
fi
if ! curl -fsSL -o "${PALEMOON_SIGNATURE}" "${PALEMOON_SIGNATURE_URL}"; then
  echo "Could not fetch the signature of ${PALEMOON_TARBALL_NAME} from ${PALEMOON_SIGNATURE_URL}"
  exit 1
fi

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

# gpgv accepts a signature by ANY key in the keyring, and exits 0 for one made by an expired or revoked key.
# So also require GOODSIG (absent in those cases),
# and that every VALIDSIG names the pinned key in its last field (the primary key's), as install_torbrowser.sh does
if ! PALEMOON_GPGV_STATUS=$(gpgv --homedir "${PALEMOON_GNUPG_HOME}" --keyring "${PALEMOON_KEYRING}" --status-fd 1 \
  "${PALEMOON_SIGNATURE}" "${PALEMOON_TARBALL}"); then
  echo "gpgv rejected the signature on ${PALEMOON_TARBALL_NAME}"
  exit 1
fi
if ! echo "${PALEMOON_GPGV_STATUS}" | grep -q '^\[GNUPG:\] GOODSIG '; then
  echo "No good signature on ${PALEMOON_TARBALL_NAME}: gpgv's lines above say why"
  exit 1
fi
PALEMOON_SIGNER=$(echo "${PALEMOON_GPGV_STATUS}" | awk '$2 == "VALIDSIG" { print $NF }' | sort -u)
if [ "${PALEMOON_SIGNER}" != "${PALEMOON_KEY_FINGERPRINT}" ]; then
  echo "${PALEMOON_TARBALL_NAME} is signed by ${PALEMOON_SIGNER:-an unknown key}, not by Pale Moon's Linux key ${PALEMOON_KEY_FINGERPRINT}"
  exit 1
fi
echo "Good signature on ${PALEMOON_TARBALL_NAME} by Pale Moon's Linux key ${PALEMOON_KEY_FINGERPRINT}"

if [ "${PALEMOON_VERIFY_ONLY}" == "yes" ]; then
  exit 0
fi

tar xf "${PALEMOON_TARBALL}" -C /opt/
ln -sf /opt/palemoon/palemoon /usr/bin/palemoon
# The tree goes to the desktop user who ran this through sudo (root otherwise):
# Pale Moon's own updater (/opt/palemoon/updater) replaces its files in place
chown -R "${SUDO_UID:-0}:${SUDO_GID:-0}" /opt/palemoon

#If you want Pale Moon to use the dictionaries from hunspell, run the following:
#rm -r /opt/palemoon/dictionaries
#ln -s /usr/share/hunspell /opt/palemoon/dictionaries
