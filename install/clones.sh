#!/bin/bash
# Digital clones — generated from published, free releases. No sudo; installs to your user plug-in folders.
# Default formats: AU, VST3 and CLAP (VST3 and CLAP on Linux). Examples: bash clones.sh clap   /   bash clones.sh --list
# On Linux it installs the plugins whose release has a Linux build and names the ones it skips.
# Every child installer is downloaded and SHA-256 checked before any installer runs.
# Each child also checks its release archive and safely replaces its own bundles.
# Installation stops on error; plugins installed earlier in the collection remain installed.
set -euo pipefail

collection='Digital clones'
plugin_count=2
names=('BRK - Tine 73' 'BRK 3-03')
versions=('0.5.2' '0.2.2')
slugs=('tine73' 'brk-303')
linux=(1 1)
urls=('https://github.com/barak007/brk-audio/releases/download/tine73-v0.5.2/install.sh' 'https://github.com/barak007/brk-audio/releases/download/brk-303-v0.2.2/install.sh')
checksums=('6b419f31adf73195f6b7fbe9550b0960079130ae0611742e0a64d5358b9430aa' 'd86188c2527f2695e7875c58ae488c4bb91f6282766e93553c2adc4fa83d33d5')
work=""

cleanup() { if [ -n "$work" ]; then rm -rf "$work"; fi; }
fail() { echo "$*" >&2; exit 1; }
usage() {
    echo "Usage: bash clones.sh [--list | --dry-run] [au] [vst3] [clap]"
    echo "Installs $collection. No formats specified: AU, VST3 and CLAP (VST3 and CLAP on Linux)."
    echo "--list shows the pinned releases; --dry-run shows the plan without downloading or installing."
}
main() {
    local formats=() list_only=0 dry_run=0 argument index installed=0 script system destination
    local chosen=()
    for argument in "$@"; do
        case "$argument" in
            au | vst3 | clap) formats+=("$argument") ;;
            --list) list_only=1 ;;
            --dry-run) dry_run=1 ;;
            -h | --help) usage; return 0 ;;
            *) usage >&2; fail "Unknown option or format: $argument" ;;
        esac
    done
    case "$(uname -s)" in
        Darwin) system="mac"; destination="$HOME/Library/Audio/Plug-Ins" ;;
        Linux) system="linux"; destination="$HOME/.vst3 and $HOME/.clap" ;;
        *) fail "These plug-ins install on macOS and Linux." ;;
    esac
    if [ ${#formats[@]} -eq 0 ]; then
        if [ "$system" = "mac" ]; then formats=(au vst3 clap); else formats=(vst3 clap); fi
    fi
    echo "$collection — $plugin_count plugins"
    for ((index=0; index<plugin_count; index++)); do
        if [ "$system" = "linux" ] && [ "${linux[$index]}" != "1" ]; then
            printf '  %s %s (no Linux build yet, skipped)\n' "${names[$index]}" "${versions[$index]}"
        else
            printf '  %s %s\n' "${names[$index]}" "${versions[$index]}"
            chosen+=("$index")
        fi
    done
    if [ "$list_only" -eq 1 ]; then return 0; fi
    if [ "${#chosen[@]}" -eq 0 ]; then fail "This collection has no published installers for this system yet."; fi
    echo "Formats: ${formats[*]}"
    echo "Destination: $destination"
    if [ "$dry_run" -eq 1 ]; then return 0; fi
    trap cleanup EXIT
    trap 'exit 130' INT
    trap 'exit 143' TERM
    work="$(mktemp -d)"
    for index in "${chosen[@]}"; do
        script="$work/${slugs[$index]}.sh"
        echo "Checking installer for ${names[$index]}..."
        curl -fL --retry 2 --proto '=https' --tlsv1.2 "${urls[$index]}" -o "$script"
        if command -v sha256sum >/dev/null 2>&1; then verify=(sha256sum -c --quiet -); else verify=(shasum -a 256 -c --quiet -); fi
        printf '%s  %s\n' "${checksums[$index]}" "$script" | "${verify[@]}" ||
            fail "Installer checksum failed for ${names[$index]}; no plugin installers were run."
    done
    for index in "${chosen[@]}"; do
        echo "Installing ${names[$index]} (${versions[$index]})..."
        if ! bash "$work/${slugs[$index]}.sh" "${formats[@]}"; then
            fail "Stopped at ${names[$index]}. $installed earlier plugins were installed; fix the error and run again."
        fi
        installed=$((installed + 1))
    done
    echo "$collection is installed. Restart your DAW or rescan plug-ins."
}

# Nothing executes until the complete file has arrived when piped from curl.
main "$@"
