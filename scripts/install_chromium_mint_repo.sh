#!/bin/bash
# Chromium from Linux Mint's apt repository (Ubuntu's chromium-browser only installs the snap, which a container
# can't run). Mint keeps only its newest build in its pool, so a pinned .deb broke within weeks; from the
# repository, apt installs the newest build, and later upgrades update it

set -e

# Mint's repository signing key ("Linux Mint Repository Signing Key <root@linuxmint.com>", RSA 4096), by its
# fingerprint: if Mint changes keys, apt-get update fails with a signature error and this needs the new one.
# MINTSUITE is the Mint release to take Chromium from: 22.3 (zena) is based on noble, and its build's
# dependencies are in 26.04 too
MINTKEY="302F0738F465C1535761F965A6616109451BBBF2"
MINTSUITE="zena"

export DEBIAN_FRONTEND="noninteractive"

apt-get update
apt-get install -y wget
mkdir -p /etc/apt/keyrings
wget -qO /etc/apt/keyrings/linuxmint.asc "https://keyserver.ubuntu.com/pks/lookup?op=get&options=mr&search=0x${MINTKEY}"
# http: packages.linuxmint.com doesn't answer on https. apt checks the index against Mint's signature,
# and each package against the index's SHA256
cat > /etc/apt/sources.list.d/linuxmint-chromium.sources <<EOF
Types: deb
URIs: http://packages.linuxmint.com
Suites: ${MINTSUITE}
Components: upstream
Architectures: amd64
Signed-By: /etc/apt/keyrings/linuxmint.asc
EOF

# Only chromium comes from Mint. Its upstream component also has its own firefox, base-files, file-roller
# and some 320 more packages, and -1 keeps every one of them from replacing Ubuntu's (or the Mozilla PPA's)
echo '
Package: chromium
Pin: release o=linuxmint
Pin-Priority: 500

Package: *
Pin: release o=linuxmint
Pin-Priority: -1
' | tee /etc/apt/preferences.d/linuxmint-chromium

apt-get update
# libasound2t64: /usr/lib/chromium/chromium links libasound.so.2, but Mint's package doesn't declare it
# (as of 158.0.8127.107)
apt-get install -y chromium libasound2t64
