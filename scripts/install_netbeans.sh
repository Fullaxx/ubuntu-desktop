#!/bin/bash
# NetBeans from Apache's own release directory. No apt repository has it (Ubuntu dropped its package, and the
# only Linux package NetBeans offers is a snap, which a container can't run). This installs the newest release
# found there, so there's no version to bump. NetBeans doesn't upgrade itself to a new release: an installed one
# stays at its version, and a new container (or a removed /opt/netbeans) gets the newest

set -e

# The JDK NetBeans runs on: 32 runs on 21, 25 or 27, and 25 is the newest LTS in 22.04 to 26.04
NBJAVAVERS=${NBJAVAVERS:-25}
DEBIAN_FRONTEND="noninteractive"
NBDIST="https://downloads.apache.org/netbeans/netbeans"

# A JDK, not only a JRE: NetBeans names a JDK as what it runs on, and its Java support needs javac
apt-get update
apt-get install -y --no-install-recommends openjdk-${NBJAVAVERS}-jdk unzip wget
if grep -q '^assistive_technologies' /etc/java-${NBJAVAVERS}-openjdk/accessibility.properties; then
  sed -e 's/^assistive_technologies/#assistive_technologies/' -i /etc/java-${NBJAVAVERS}-openjdk/accessibility.properties
fi

# Apache keeps only the current release in this directory, so its highest version is the newest:
# one request, no probing
NBVERS=$(wget -qO- "${NBDIST}/" | grep -o -E 'href="[0-9]+(\.[0-9]+)*/"' | grep -o -E '[0-9]+(\.[0-9]+)*' | sort -V | tail -1)
if [ -z "${NBVERS}" ]; then
  echo "No NetBeans release found in ${NBDIST}/"
  exit 1
fi
# NBFILE comes from Apache's listing, so its uses below are quoted
NBFILE="netbeans-${NBVERS}-bin.zip"

# The zip from Apache's CDN, its SHA-512 from downloads.apache.org, where Apache asks that checksums come from
cd /tmp/
wget "https://dlcdn.apache.org/netbeans/netbeans/${NBVERS}/${NBFILE}" -O "${NBFILE}"
wget "${NBDIST}/${NBVERS}/${NBFILE}.sha512" -O "${NBFILE}.sha512"
sha512sum -c "${NBFILE}.sha512"
rm "${NBFILE}.sha512"

# Install NetBeans
cd /opt/
unzip "/tmp/${NBFILE}"
rm "/tmp/${NBFILE}"
