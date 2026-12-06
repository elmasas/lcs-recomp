#!/usr/bin/env bash
# Shared by the macOS launchers; may also be sourced before running CTest.
if [[ "$(uname -s)" != Darwin ]]; then
    echo "This script requires macOS." >&2
    return 1
fi

# Finder and non-login shells may not include Homebrew in PATH.
if ! command -v brew >/dev/null 2>&1; then
    for lcs_brew_bin in /opt/homebrew/bin /usr/local/bin; do
        if [[ -x "$lcs_brew_bin/brew" ]]; then
            export PATH="$lcs_brew_bin:$PATH"
            break
        fi
    done
fi
if command -v brew >/dev/null 2>&1; then
    lcs_brew_prefix=$(brew --prefix)
    export CMAKE_PREFIX_PATH="$lcs_brew_prefix${CMAKE_PREFIX_PATH:+:$CMAKE_PREFIX_PATH}"
    export PKG_CONFIG_PATH="$lcs_brew_prefix/lib/pkgconfig:$lcs_brew_prefix/share/pkgconfig${PKG_CONFIG_PATH:+:$PKG_CONFIG_PATH}"
    # Homebrew's MoltenVK manifest is not always in the loader's search path.
    # Preserve explicit driver selection and a configured LunarG Vulkan SDK.
    if [[ -z "${VK_DRIVER_FILES:-}" && -z "${VK_ICD_FILENAMES:-}" && -z "${VULKAN_SDK:-}" ]]; then
        lcs_moltenvk_icd="$lcs_brew_prefix/opt/molten-vk/etc/vulkan/icd.d/MoltenVK_icd.json"
        if [[ -f "$lcs_moltenvk_icd" ]]; then
            export VK_DRIVER_FILES="$lcs_moltenvk_icd"
        fi
    fi
fi
unset lcs_brew_bin lcs_brew_prefix lcs_moltenvk_icd
