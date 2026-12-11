#!/bin/bash

set -e

# The release to install: a newer one needs only these two lines changed.
# ZEN_BROWSER_TARBALL_SHA256 is the sha256 digest GitHub lists for that release's zen.linux-x86_64.tar.xz
ZEN_BROWSER_VERSION="1.26b"
ZEN_BROWSER_TARBALL_SHA256="2996c430c1d3e69cc0e18d562d42beaf10749a6b44c8f9104e145cee1e7f951d"

export DEBIAN_FRONTEND="noninteractive"
# The URL names the x86_64 tarball as Zen's releases do now (1.0.1-a.4's was zen.linux-specific.tar.bz2),
# so a release that names it differently needs the URL changed too
ZEN_BROWSER_TARBALL_URL="https://github.com/zen-browser/desktop/releases/download/${ZEN_BROWSER_VERSION}/zen.linux-x86_64.tar.xz"
ZEN_BROWSER_TARBALL="/tmp/zen.tar.xz"

apt-get update
# xz-utils: tar needs xz to unpack the .tar.xz (it was bzip2 for the old .tar.bz2)
apt-get install -y xz-utils libasound2t64
apt-get clean

wget ${ZEN_BROWSER_TARBALL_URL} -O ${ZEN_BROWSER_TARBALL}
echo "${ZEN_BROWSER_TARBALL_SHA256} ${ZEN_BROWSER_TARBALL}" | sha256sum -c
tar xf ${ZEN_BROWSER_TARBALL} -C /opt
rm ${ZEN_BROWSER_TARBALL}

cd /usr/bin
ln -s /opt/zen/zen zenbrowser

