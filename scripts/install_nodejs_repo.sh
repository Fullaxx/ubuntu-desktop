#!/bin/bash
# NodeSource's apt repository for one major version of Node.js (https://github.com/nodesource/distributions).
# Usage: install_nodejs_repo.sh <MAJOR VERSION>   for example 24; then apt-get install nodejs installs it
#
# This does what NodeSource's setup_<major>.x script does, rather than pipe that script to bash as root,
# which would run code fetched at install time, unseen: NodeSource's key in /usr/share/keyrings,
# a deb822 .sources file that names it in Signed-By, and NodeSource's pins, which make apt take nodejs
# (and N|Solid) from NodeSource over Ubuntu's own. The paths are NodeSource's,
# so where its script already ran, this replaces that setup instead of adding a second one

set -e

if [ $# -ne 1 ] || ! [[ "$1" =~ ^[1-9][0-9]*$ ]]; then
  >&2 echo "usage: ${0##*/} <MAJOR VERSION>   (for example 24)"
  exit 1
fi
NODEJS_MAJOR_VERSION="$1"
NODESOURCE_REPO_URL="https://deb.nodesource.com/node_${NODEJS_MAJOR_VERSION}.x"
NODESOURCE_KEY_URL="https://deb.nodesource.com/gpgkey/nodesource-repo.gpg.key"

export DEBIAN_FRONTEND="noninteractive"
apt-get update
# curl fetches the key, and gnupg dearmors it
apt-get install -y curl gnupg

# Which majors NodeSource serves changes as Node.js releases come and go (in 2026-12: 16, 18 and 20 to 27,
# but not 17 or 19), so it's asked, not listed: one request, for that repository's Release file
if ! curl -fsSI "${NODESOURCE_REPO_URL}/dists/nodistro/Release" >/dev/null; then
  >&2 echo "NodeSource has no repository for Node.js ${NODEJS_MAJOR_VERSION} (${NODESOURCE_REPO_URL})"
  exit 2
fi

# The key is fetched first, so a failed download leaves the old one in place
NODESOURCE_KEY=$(curl -fsSL "${NODESOURCE_KEY_URL}")
echo "${NODESOURCE_KEY}" | gpg --dearmor > /usr/share/keyrings/nodesource.gpg
cat > /etc/apt/sources.list.d/nodesource.sources <<EOF
Types: deb
URIs: ${NODESOURCE_REPO_URL}
Suites: nodistro
Components: main
Architectures: $(dpkg --print-architecture)
Signed-By: /usr/share/keyrings/nodesource.gpg
EOF
printf 'Package: nodejs\nPin: origin deb.nodesource.com\nPin-Priority: 600\n' > /etc/apt/preferences.d/nodejs
printf 'Package: nsolid\nPin: origin deb.nodesource.com\nPin-Priority: 600\n' > /etc/apt/preferences.d/nsolid
# NodeSource's older setup scripts wrote a one-line source: next to this one, apt would refuse the repository
rm -f /etc/apt/sources.list.d/nodesource.list

apt-get update
echo "NodeSource's repository for Node.js ${NODEJS_MAJOR_VERSION} is set up: apt-get install nodejs installs it"
