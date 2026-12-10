#!/bin/bash

set -e

# The release to install: a newer one needs only these two lines changed.
# SHA is the sha256 digest GitHub lists for that release's zen.linux-x86_64.tar.xz
ZBVERS="1.26b"
SHA="2996c430c1d3e69cc0e18d562d42beaf10749a6b44c8f9104e145cee1e7f951d"

export DEBIAN_FRONTEND="noninteractive"
# The URL names the x86_64 tarball as Zen's releases do now (1.0.1-a.4's was zen.linux-specific.tar.bz2),
# so a release that names it differently needs the URL changed too
URL="https://github.com/zen-browser/desktop/releases/download/${ZBVERS}/zen.linux-x86_64.tar.xz"
TARBALL="/tmp/zen.tar.xz"

apt-get update
# xz-utils: tar needs xz to unpack the .tar.xz (it was bzip2 for the old .tar.bz2)
apt-get install -y xz-utils libasound2t64
apt-get clean

wget ${URL} -O ${TARBALL}
echo "${SHA} ${TARBALL}" | sha256sum -c
tar xf ${TARBALL} -C /opt
rm ${TARBALL}

cd /usr/bin
ln -s /opt/zen/zen zenbrowser

