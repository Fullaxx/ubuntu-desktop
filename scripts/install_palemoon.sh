#!/bin/bash

set -e

export DEBIAN_FRONTEND="noninteractive"
#PALEMOON_VERSION=`curl -s http://linux.palemoon.org/download/mainline/ | grep -A 5 'Download x64 - GTK3 tarball' | grep 'Version:' | awk '{print $2}' | cut -d\< -f1`
PALEMOON_TARBALL_PATH=`curl -s http://linux.palemoon.org/download/mainline/ | grep 'Download x64 - GTK3 tarball' | cut -d\" -f2`
PALEMOON_TARBALL_SHA256=`curl -s http://linux.palemoon.org/download/mainline/ | grep -A 5 'Download x64 - GTK3 tarball' | grep 'SHA-256:' | awk '{print $2}' | cut -d\< -f1`
PALEMOON_TARBALL_URL="http://linux.palemoon.org/${PALEMOON_TARBALL_PATH}"
PALEMOON_TARBALL="/tmp/palemoon.tar.xz"

apt-get update
apt-get install -y libdbus-glib-1-2 libgtk-3-0t64 libnss3 yaru-theme-icon xz-utils libasound2t64

wget ${PALEMOON_TARBALL_URL} -O ${PALEMOON_TARBALL}
echo "${PALEMOON_TARBALL_SHA256} ${PALEMOON_TARBALL}" | sha256sum -c
tar xf ${PALEMOON_TARBALL} -C /opt/
ln -s /opt/palemoon/palemoon /usr/bin/palemoon
chown -R ${SUDO_UID}:${SUDO_GID} /opt/palemoon
rm ${PALEMOON_TARBALL}

#If you want Pale Moon to use the dictionaries from hunspell, run the following:
#rm -r /opt/palemoon/dictionaries
#ln -s /usr/share/hunspell /opt/palemoon/dictionaries
