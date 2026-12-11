#!/bin/bash

set -e

# The release to install: a newer one needs only these two lines changed.
# SourceForge lists only SHA-1 and MD5 for its files,
# so DEADBEEF_TARBALL_SHA256 is the sha256 of the release's tarball,
# taken from a download whose SHA-1 and MD5 matched SourceForge's
DEADBEEF_VERSION="1.10.4"
DEADBEEF_TARBALL_SHA256="b260082b8925ede399d74dec541bf7a3d6519015f1767b931320e2d563839c7c"

export DEBIAN_FRONTEND="noninteractive"
DEADBEEF_TARBALL_URL="https://downloads.sourceforge.net/project/deadbeef/Builds/${DEADBEEF_VERSION}/linux/deadbeef-static_${DEADBEEF_VERSION}-1_x86_64.tar.bz2"
DEADBEEF_TARBALL="/tmp/deadbeef.tar.bz2"

wget ${DEADBEEF_TARBALL_URL} -O ${DEADBEEF_TARBALL}
echo "${DEADBEEF_TARBALL_SHA256} ${DEADBEEF_TARBALL}" | sha256sum -c
tar xf ${DEADBEEF_TARBALL} -C /opt/
mv /opt/deadbeef-${DEADBEEF_VERSION} /opt/deadbeef
rm ${DEADBEEF_TARBALL}
