#!/bin/bash

# Herdr app module (distribution independent)
# The mods live in github.com/NuclleaR/herdr-mods and install with its `hm` CLI.
# A clone at ~/dev/herdr-mods is used as is (symlinks, edits apply live);
# without one, the latest release is downloaded. Run it again after every Herdr
# update: it rebuilds nr-tabs, nr-files and nr-layout from what Herdr ships.

COMMON_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

source "$COMMON_DIR/logger.sh"
source "$COMMON_DIR/utils.sh"

HERDR_MODS_CLONE="${HERDR_MODS_CLONE:-$HOME/dev/herdr-mods}"
HERDR_MODS_INSTALL="https://github.com/NuclleaR/herdr-mods/releases/latest/download/install.sh"

setup_herdr_mods() {
    if [[ -x "$HERDR_MODS_CLONE/cli/hm" ]]; then
        log_info "Herdr mods from the clone $HERDR_MODS_CLONE"
        "$HERDR_MODS_CLONE/cli/hm" dev "$HERDR_MODS_CLONE" && "$HERDR_MODS_CLONE/cli/hm" add all
    else
        log_info "Herdr mods from the latest herdr-mods release"
        curl -fsSL "$HERDR_MODS_INSTALL" | bash -s -- all
    fi
}

# Run only when executed directly, not when sourced
if [[ "${BASH_SOURCE[0]}" == "$0" ]]; then
    set -euo pipefail
    setup_herdr_mods
fi
