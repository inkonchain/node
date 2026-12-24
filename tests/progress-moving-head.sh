#!/usr/bin/env bash
set -eu
script="$PWD/progress.sh"
dir=$(mktemp -d)
trap 'rm -rf "$dir"' EXIT
cd "$dir"
export ETH_RPC_URL=http://local.test
sleep() { touch sampled; }
cast() {
    if [[ $1 == chain-id ]]; then
        echo 57073
    elif [[ $3 == "$ETH_RPC_URL" ]]; then
        if [[ -f sampled ]]; then echo 120; else echo 100; fi
    else
        if [[ -f sampled ]]; then echo 720; else echo "$initial_head"; fi
    fi
}
export -f cast sleep
# Local gains 20 blocks while the network gains 10. Closing 600 takes 10 minutes.
initial_head=710 bash "$script" | grep -Fx 'Minutes until sync completed: 10'
rm sampled
if initial_head=700 bash "$script" >output 2>&1; then
    echo 'Unexpected ETA for a constant gap' >&2
    exit 1
fi
grep -F 'not catching up' output
