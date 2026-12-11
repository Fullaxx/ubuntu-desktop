#!/bin/bash
# Find, download and verify the current Pale Moon release with the installer's
# own code, so this test and scripts/install_palemoon.sh cannot drift apart.

set -e

exec "$(dirname "$0")/../scripts/install_palemoon.sh" --verify-only
