#!/usr/bin/env bash
# (Re)start hypridle with the timeouts chosen in Settings, if any.
state="${XDG_STATE_HOME:-$HOME/.local/state}/kricing/hypridle.conf"
pkill -x hypridle
if [[ -s $state ]]; then
    exec hypridle -c "$state"
fi
exec hypridle
