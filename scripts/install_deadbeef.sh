#!/bin/bash
# Install DeaDBeeF's static build from SourceForge into /opt/deadbeef, after checking its SHA-256.
#
# Usage: install_deadbeef.sh                download, check and install
#        install_deadbeef.sh --verify-only  download and check only (tests/deadbeef.sh)

set -e

# The release to install: a newer one needs only these two lines changed.
# SourceForge lists only SHA-1 and MD5 for its files,
# so DEADBEEF_TARBALL_SHA256 is the sha256 of the release's tarball,
# taken from a download whose SHA-1 and MD5 matched SourceForge's
DEADBEEF_VERSION="1.10.4"
DEADBEEF_TARBALL_SHA256="b260082b8925ede399d74dec541bf7a3d6519015f1767b931320e2d563839c7c"

# --verify-only stops after the check, before anything is installed, so it needs no root.
# tests/deadbeef.sh runs it that way, so the monthly check fetches the very file this script installs
DEADBEEF_VERIFY_ONLY="no"
if [ $# -eq 1 ] && [ "$1" == "--verify-only" ]; then
  DEADBEEF_VERIFY_ONLY="yes"
elif [ $# -ne 0 ]; then
  echo "usage: ${0##*/} [--verify-only]" >&2
  exit 1
fi

export DEBIAN_FRONTEND="noninteractive"
DEADBEEF_TARBALL_URL="https://downloads.sourceforge.net/project/deadbeef/Builds/${DEADBEEF_VERSION}/linux/deadbeef-static_${DEADBEEF_VERSION}-1_x86_64.tar.bz2"
DEADBEEF_TARBALL="/tmp/deadbeef.tar.bz2"

wget ${DEADBEEF_TARBALL_URL} -O ${DEADBEEF_TARBALL}
echo "${DEADBEEF_TARBALL_SHA256} ${DEADBEEF_TARBALL}" | sha256sum -c
if [ "${DEADBEEF_VERIFY_ONLY}" == "yes" ]; then
  rm ${DEADBEEF_TARBALL}
  exit 0
fi
tar xf ${DEADBEEF_TARBALL} -C /opt/
mv /opt/deadbeef-${DEADBEEF_VERSION} /opt/deadbeef
rm ${DEADBEEF_TARBALL}
