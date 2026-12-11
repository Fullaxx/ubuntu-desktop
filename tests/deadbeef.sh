#!/bin/bash

set -e

export DEBIAN_FRONTEND="noninteractive"
DEADBEEF_VERSION="1.10.3"
DEADBEEF_TARBALL_URL="https://downloads.sourceforge.net/project/deadbeef/Builds/${DEADBEEF_VERSION}/linux/deadbeef-static_${DEADBEEF_VERSION}-1_x86_64.tar.bz2"
DEADBEEF_TARBALL="/tmp/deadbeef.tar.bz2"

wget ${DEADBEEF_TARBALL_URL} -O ${DEADBEEF_TARBALL}
rm ${DEADBEEF_TARBALL}
