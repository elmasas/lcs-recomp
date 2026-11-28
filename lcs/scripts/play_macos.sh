#!/usr/bin/env bash
set -euo pipefail
script_dir=$(cd "$(dirname "$0")" && pwd)
source "$script_dir/macos_env.sh"
repo=$(cd "$script_dir/../.." && pwd)
lcs_dir=$(cd "$script_dir/.." && pwd)
bin="${LCS_BUILD_DIR:-$repo/out/lcs-macos}/lcs/LCSNative"
if [[ ! -x "$bin" ]]; then
    echo "LCSNative not found at $bin" >&2
    echo "Build it first: lcs/scripts/build_macos.sh" >&2
    exit 3
fi
game="$lcs_dir/game"
if [[ $# -gt 0 && "$1" != -* ]]; then
    game=$1
    shift
fi
if [[ ! -f "$game/EBOOT.ELF" ]]; then
    echo "Game root $game has no EBOOT.ELF" >&2
    exit 4
fi
config="$lcs_dir/config/LCSNative.ini"
if [[ -f "$game/LCSNative.ini" ]]; then
    config="$game/LCSNative.ini"
fi
export PSPRECOMP_CONFIG="${PSPRECOMP_CONFIG:-$config}"
exec "$bin" --game "$game" "$@"
