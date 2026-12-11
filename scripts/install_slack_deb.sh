#!/bin/bash
# https://slack.com/downloads/linux

set -e

# The release to install: a newer one needs only these two lines changed.
# https://slack.com/api/desktop.latestRelease?arch=x64&variant=deb names the newest. Slack publishes no checksum,
# so SLACK_PACKAGE_SHA256 is the sha256 of the release's .deb as downloaded from Slack when it was set here
SLACK_VERSION="4.53.292"
SLACK_PACKAGE_SHA256="c6316a7d15ebc17527a287f88aa27bed89869b15f32c5abe610475c134c910fd"

export DEBIAN_FRONTEND="noninteractive"
SLACK_PACKAGE_URL="https://downloads.slack-edge.com/desktop-releases/linux/x64/${SLACK_VERSION}/slack-desktop-${SLACK_VERSION}-amd64.deb"
SLACK_PACKAGE_FILE="/tmp/slack.deb"

apt-get update
# libasound2t64: /usr/lib/slack/slack links libasound.so.2, but Slack's package doesn't depend on it
# (4.53.292 only recommends "pulseaudio | libasound2"); naming it also keeps apt from picking pulseaudio.
# libglib2.0-bin: Slack depends on one of kde-cli-tools | kde-runtime | trash-cli | libglib2.0-bin | gvfs-bin
# (tools to move files to the trash), and apt picks the first: kde-cli-tools pulled in 237 packages here
# on 26.04 (296 on noble), libglib2.0-bin leaves 48 (53)
apt-get install -y wget libasound2t64 libglib2.0-bin

wget ${SLACK_PACKAGE_URL} -O ${SLACK_PACKAGE_FILE}
echo "${SLACK_PACKAGE_SHA256} ${SLACK_PACKAGE_FILE}" | sha256sum -c
# apt-get (not dpkg -i) resolves the package's dependencies before installing, and fails if it can't
# (dpkg -i || apt-get install -f removed an uninstallable package and still exited 0)
apt-get install -y ${SLACK_PACKAGE_FILE}
rm ${SLACK_PACKAGE_FILE}
