#!/bin/bash
# Download and verify the DeaDBeeF release the installer pins, with the installer's
# own code, so this test and scripts/install_deadbeef.sh cannot drift apart.

set -e

exec "$(dirname "$0")/../scripts/install_deadbeef.sh" --verify-only
