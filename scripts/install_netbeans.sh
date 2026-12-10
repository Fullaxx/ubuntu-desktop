#!/bin/bash
# NetBeans from Apache's own release directory. No apt repository has it (Ubuntu dropped its package, and the
# only Linux package NetBeans offers is a snap, which a container can't run). This installs the newest release
# found there, so there's no version to bump. NetBeans doesn't upgrade itself to a new release: an installed one
# stays at its version, and a new container (or a removed /opt/netbeans) gets the newest

set -e

# The JDK NetBeans runs on: 32 runs on 21, 25 or 27, and 25 is the newest LTS in 22.04 to 26.04
NETBEANS_JAVA_VERSION=${NETBEANS_JAVA_VERSION:-25}
DEBIAN_FRONTEND="noninteractive"
NETBEANS_RELEASES_URL="https://downloads.apache.org/netbeans/netbeans"

# A JDK, not only a JRE: NetBeans names a JDK as what it runs on, and its Java support needs javac
apt-get update
apt-get install -y --no-install-recommends openjdk-${NETBEANS_JAVA_VERSION}-jdk unzip wget
if grep -q '^assistive_technologies' /etc/java-${NETBEANS_JAVA_VERSION}-openjdk/accessibility.properties; then
  sed -e 's/^assistive_technologies/#assistive_technologies/' -i /etc/java-${NETBEANS_JAVA_VERSION}-openjdk/accessibility.properties
fi

# Apache keeps only the current release in this directory, so its highest version is the newest:
# one request, no probing
NETBEANS_VERSION=$(wget -qO- "${NETBEANS_RELEASES_URL}/" | grep -o -E 'href="[0-9]+(\.[0-9]+)*/"' | grep -o -E '[0-9]+(\.[0-9]+)*' | sort -V | tail -1)
if [ -z "${NETBEANS_VERSION}" ]; then
  echo "No NetBeans release found in ${NETBEANS_RELEASES_URL}/"
  exit 1
fi
# NETBEANS_ZIP comes from Apache's listing, so its uses below are quoted
NETBEANS_ZIP="netbeans-${NETBEANS_VERSION}-bin.zip"

# The zip from Apache's CDN, its SHA-512 from downloads.apache.org, where Apache asks that checksums come from
cd /tmp/
wget "https://dlcdn.apache.org/netbeans/netbeans/${NETBEANS_VERSION}/${NETBEANS_ZIP}" -O "${NETBEANS_ZIP}"
wget "${NETBEANS_RELEASES_URL}/${NETBEANS_VERSION}/${NETBEANS_ZIP}.sha512" -O "${NETBEANS_ZIP}.sha512"
sha512sum -c "${NETBEANS_ZIP}.sha512"
rm "${NETBEANS_ZIP}.sha512"

# Install NetBeans
cd /opt/
unzip "/tmp/${NETBEANS_ZIP}"
rm "/tmp/${NETBEANS_ZIP}"
