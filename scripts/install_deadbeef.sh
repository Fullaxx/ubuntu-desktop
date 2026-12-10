#!/bin/bash

set -e

# The release to install: a newer one needs only these two lines changed.
# SourceForge lists only SHA-1 and MD5 for its files, so SHA is the sha256 of the release's tarball,
# taken from a download whose SHA-1 and MD5 matched SourceForge's
DBVERS="1.10.4"
SHA="b260082b8925ede399d74dec541bf7a3d6519015f1767b931320e2d563839c7c"

export DEBIAN_FRONTEND="noninteractive"
URL="https://downloads.sourceforge.net/project/deadbeef/Builds/${DBVERS}/linux/deadbeef-static_${DBVERS}-1_x86_64.tar.bz2"
TARBALL="/tmp/deadbeef.tar.bz2"

wget ${URL} -O ${TARBALL}
echo "${SHA} ${TARBALL}" | sha256sum -c
tar xf ${TARBALL} -C /opt/
mv /opt/deadbeef-${DBVERS} /opt/deadbeef
rm ${TARBALL}
