#!/usr/bin/env bash
set -euo pipefail
script_dir=$(cd "$(dirname "$0")" && pwd)
source "$script_dir/macos_env.sh"
repo=$(cd "$script_dir/../.." && pwd)
build="${LCS_BUILD_DIR:-$repo/out/lcs-macos}"

for tool in cmake ninja pkg-config; do
    if ! command -v "$tool" >/dev/null 2>&1; then
        echo "Missing $tool. Install the macOS dependencies listed in README.md." >&2
        exit 2
    fi
done
cmake -S "$repo" -B "$build" -G Ninja -DCMAKE_BUILD_TYPE=Release "$@"
# Large generated translation units need substantial memory. Allow an override.
cmake --build "$build" --parallel "${CMAKE_BUILD_PARALLEL_LEVEL:-4}"
