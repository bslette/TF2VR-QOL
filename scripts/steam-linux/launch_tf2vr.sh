#!/usr/bin/env bash
# Steam Launch Options wrapper for Titanfall 2 VR on Linux (Proton).
# Usage in Steam -> Titanfall 2 -> Properties -> Launch Options:
#   /path/to/TF2VR-QOL/scripts/steam-linux/launch_tf2vr.sh %command%
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

find_tf2_dir() {
    if [ -n "${TF2_DIR:-}" ] && [ -f "$TF2_DIR/Titanfall2VRLauncher.exe" ]; then
        printf '%s\n' "$TF2_DIR"
        return 0
    fi

    if [ -n "${STEAM_COMPAT_INSTALL_PATH:-}" ] && [ -f "$STEAM_COMPAT_INSTALL_PATH/Titanfall2VRLauncher.exe" ]; then
        printf '%s\n' "$STEAM_COMPAT_INSTALL_PATH"
        return 0
    fi

    local vdf
    for vdf in \
        "$HOME/.local/share/Steam/steamapps/libraryfolders.vdf" \
        "$HOME/.steam/steam/steamapps/libraryfolders.vdf" \
        "$HOME/.var/app/com.valvesoftware.Steam/.local/share/Steam/steamapps/libraryfolders.vdf"; do
        [ -f "$vdf" ] || continue
        local lib
        while IFS= read -r lib; do
            if [ -f "$lib/steamapps/common/Titanfall2/Titanfall2VRLauncher.exe" ]; then
                printf '%s\n' "$lib/steamapps/common/Titanfall2"
                return 0
            fi
        done < <(sed -n 's/^[[:space:]]*"path"[[:space:]]*"\([^"]*\)".*/\1/p' "$vdf")
    done

    return 1
}

GAME_DIR="$(find_tf2_dir)" || {
    echo "error: could not locate Titanfall2VRLauncher.exe; set TF2_DIR=/path/to/Titanfall2" >&2
    exit 1
}

to_win_path() {
    printf 'Z:%s' "${1//\//\\}"
}

BAT_WIN="$(to_win_path "$SCRIPT_DIR/launch_vr.bat")"
GAME_WIN="$(to_win_path "$GAME_DIR")"

export TF2VR_OPENXR=1
export TF2VR_EA_WAIT="${TF2VR_EA_WAIT:-25}"

# Replace Steam's steam2ea:// (or Titanfall2.exe) target in %command% with
# cmd.exe /c launch_vr.bat so EA App starts without Northstar hanging on
# WaitForInputIdle under Proton.
args=()
replaced=0
for arg in "$@"; do
    case "$arg" in
        steam2ea://*|*Titanfall2.exe)
            args+=("cmd.exe" "/c" "$BAT_WIN" "$GAME_WIN")
            replaced=1
            ;;
        *)
            args+=("$arg")
            ;;
    esac
done

if [ "$replaced" -eq 0 ]; then
    args+=("cmd.exe" "/c" "$BAT_WIN" "$GAME_WIN")
fi

exec "${args[@]}"
