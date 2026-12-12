#!/bin/bash
# Find, download and verify the current Commet release with the installer's
# own code, so this test and scripts/install_commet_deb.sh cannot drift apart.

set -e

exec "$(dirname "$0")/../scripts/install_commet_deb.sh" --verify-only
