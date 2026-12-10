#!/bin/bash
# Eclipse from the Eclipse Packaging Project (https://www.eclipse.org/downloads/packages/). No apt repository has
# it, so this installs EPP's current release, the one its release.xml names: there's no version to bump.
# Eclipse doesn't move itself to a new release: an installed one stays at its version, and a new container
# (or a removed /opt/eclipse_*) gets the newest.
# ECLIPSE_PACKAGE (CPP, JAVA or PHP) picks the package: the eclipse_*.sh launchers pass it through sudo,
# whose env_keep in conf/sudo lets it through

set -e

bailmsg()
{
  xmessage "$1" &
  exit 1
}

ECLIPSE_PACKAGE=${ECLIPSE_PACKAGE:-CPP}
export DEBIAN_FRONTEND="noninteractive"
EPP_RELEASES_URL="https://download.eclipse.org/technology/epp/downloads/release"

# EPP_PACKAGE_NAME: the package's name in EPP's file names
case "${ECLIPSE_PACKAGE}" in
   'CPP') EPP_PACKAGE_NAME="cpp";  ECLIPSE_INSTALL_DIR="/opt/eclipse_cpp" ;;
  'JAVA') EPP_PACKAGE_NAME="java"; ECLIPSE_INSTALL_DIR="/opt/eclipse_java" ;;
   'PHP') EPP_PACKAGE_NAME="php";  ECLIPSE_INSTALL_DIR="/opt/eclipse_php" ;;
       *) bailmsg "Eclipse ${ECLIPSE_PACKAGE} not supported!"
esac

# No Java here: each package brings its own (JustJ; 2026-12's is Java 25, which it requires), and eclipse.ini
# points at it. libwebkit2gtk-4.1-0: Eclipse's browser views (welcome, help) use WebKitGTK. It used to come
# with webkit2gtk-driver, which 26.04 has renamed; the library has the same name on both releases
apt-get update
apt-get install -y libwebkit2gtk-4.1-0 wget

# EPP's release.xml names the current release in <present> (2026-12/R now): one request, no probing
ECLIPSE_RELEASE=$(wget -qO- "${EPP_RELEASES_URL}/release.xml" | grep -o -E '<present>[0-9]{4}-[0-9]{2}/R</present>' | grep -o -E '[0-9]{4}-[0-9]{2}')
if [ -z "${ECLIPSE_RELEASE}" ]; then
  echo "No current release found in ${EPP_RELEASES_URL}/release.xml"
  exit 1
fi
# ECLIPSE_TARBALL comes from release.xml, so its uses below are quoted
ECLIPSE_TARBALL="eclipse-${EPP_PACKAGE_NAME}-${ECLIPSE_RELEASE}-R-linux-gtk-x86_64.tar.gz"

# The tarball from a mirror (download.php with r=1 redirects to one), its SHA-512 from download.eclipse.org
cd /tmp/
wget "https://www.eclipse.org/downloads/download.php?file=/technology/epp/downloads/release/${ECLIPSE_RELEASE}/R/${ECLIPSE_TARBALL}&r=1" -O "${ECLIPSE_TARBALL}"
wget "${EPP_RELEASES_URL}/${ECLIPSE_RELEASE}/R/${ECLIPSE_TARBALL}.sha512" -O "${ECLIPSE_TARBALL}.sha512"
sha512sum -c "${ECLIPSE_TARBALL}.sha512"
# Every package unpacks to an eclipse/ folder, so it goes straight into its own install folder, without that
# level: unpacked in /tmp and moved, two installs at once would share /tmp/eclipse and mix their files, and an
# install after an interrupted one would move the leftover along
mkdir -p "${ECLIPSE_INSTALL_DIR}"
tar xzf "${ECLIPSE_TARBALL}" -C "${ECLIPSE_INSTALL_DIR}" --strip-components=1
rm "${ECLIPSE_TARBALL}" "${ECLIPSE_TARBALL}.sha512"

# Install Eclipse
chown -R ${SUDO_UID}:${SUDO_GID} ${ECLIPSE_INSTALL_DIR}
cp ${ECLIPSE_INSTALL_DIR}/icon.xpm /usr/share/pixmaps/eclipse.xpm

if [ "${ECLIPSE_PACKAGE}" == "CPP" ]; then
ln -s ${ECLIPSE_INSTALL_DIR}/eclipse /usr/local/bin/eclipse_cpp
echo '
[Desktop Entry]
Name=Eclipse CPP
Type=Application
Exec=env UBUNTU_MENUPROXY=0 eclipse_cpp
Terminal=false
Icon=eclipse
Comment=Integrated Development Environment
NoDisplay=false
Categories=Development;IDE;
Name[en]=Eclipse CPP
' | tee /usr/share/applications/eclipse_cpp.desktop
fi

if [ "${ECLIPSE_PACKAGE}" == "JAVA" ]; then
ln -s ${ECLIPSE_INSTALL_DIR}/eclipse /usr/local/bin/eclipse_java
echo '
[Desktop Entry]
Name=Eclipse JAVA
Type=Application
Exec=env UBUNTU_MENUPROXY=0 eclipse_java
Terminal=false
Icon=eclipse
Comment=Integrated Development Environment
NoDisplay=false
Categories=Development;IDE;
Name[en]=Eclipse JAVA
' | tee /usr/share/applications/eclipse_java.desktop
fi

if [ "${ECLIPSE_PACKAGE}" == "PHP" ]; then
ln -s ${ECLIPSE_INSTALL_DIR}/eclipse /usr/local/bin/eclipse_php
echo '
[Desktop Entry]
Name=Eclipse PHP
Type=Application
Exec=env UBUNTU_MENUPROXY=0 eclipse_php
Terminal=false
Icon=eclipse
Comment=Integrated Development Environment
NoDisplay=false
Categories=Development;IDE;
Name[en]=Eclipse PHP
' | tee /usr/share/applications/eclipse_php.desktop
fi
