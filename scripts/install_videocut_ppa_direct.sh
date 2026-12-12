#!/bin/bash

set -e

export DEBIAN_FRONTEND="noninteractive"

# VideoCut from its author's PPA (ppa:jentiger-moratai/mediatools, "Launchpad PPA for Kanehekili"):
# Ubuntu's archive has no videocut, and the PPA builds 3.2.3 for 24.04 and 26.04 alike,
# against each release's own FFmpeg and PyQt6. It ships only its author's own apps
# (seven in December 2026, none of them in Ubuntu's archive), so adding it changes no other package's candidate.
# The PPA is added by hand, as install_nextcloud_ppa_direct.sh adds Nextcloud's: its signing key (fingerprint from
# Launchpad; RSA 4096) and a .sources file named as add-apt-repository names it. add-apt-repository itself would
# need software-properties-common, which pulls in packagekit, polkitd and unattended-upgrades; this needs only wget.
# If the PPA's signing key changes, apt-get update fails with a signature error:
# install_videocut_ppa.sh (add-apt-repository fetches the current key) still works,
# and PPAKEY needs the new fingerprint from the PPA's Launchpad page
PPAKEY="9FF4B0ED704DB5D5678335C910FA0B428C349916"
. /etc/os-release

apt-get update
apt-get install -y wget
mkdir -p /etc/apt/keyrings
wget -qO /etc/apt/keyrings/jentiger-moratai-ubuntu-mediatools.asc "https://keyserver.ubuntu.com/pks/lookup?op=get&options=mr&search=0x${PPAKEY}"
cat > "/etc/apt/sources.list.d/jentiger-moratai-ubuntu-mediatools-${VERSION_CODENAME}.sources" <<EOF
Types: deb
URIs: https://ppa.launchpadcontent.net/jentiger-moratai/mediatools/ubuntu/
Suites: ${VERSION_CODENAME}
Components: main
Signed-By: /etc/apt/keyrings/jentiger-moratai-ubuntu-mediatools.asc
EOF

apt-get update
apt-get install -y videocut
