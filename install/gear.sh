#!/bin/bash
# Gear plugins — generated from published, free releases. No sudo; installs to your user plug-in folders.
# Default formats: AU, VST3 and CLAP (VST3 and CLAP on Linux). Examples: bash gear.sh clap   /   bash gear.sh --list
# On Linux it installs the plugins whose release has a Linux build and names the ones it skips.
# Every child installer is downloaded and SHA-256 checked before any installer runs.
# Each child also checks its release archive and safely replaces its own bundles.
# Installation stops on error; plugins installed earlier in the collection remain installed.
set -euo pipefail

collection='Gear plugins'
plugin_count=3
names=('Gear Tube' 'Gear Comp' 'Gear Exciter')
versions=('0.1.4' '0.1.4' '0.1.4')
slugs=('gear-tube' 'gear-comp' 'gear-exciter')
linux=(1 1 1)
urls=('https://github.com/barak007/brk-audio/releases/download/gear-tube-v0.1.4/install.sh' 'https://github.com/barak007/brk-audio/releases/download/gear-comp-v0.1.4/install.sh' 'https://github.com/barak007/brk-audio/releases/download/gear-exciter-v0.1.4/install.sh')
checksums=('33d05434fcce540c613c7de81297b918605d3a90b2e51060096a1d3b9e818e7f' 'f00104f7e85ff51a2d2e7a484a8c9bed7c380cecb88028abccaf94119269222c' '453545fb92491aeab24034898c7575d66a826f614adf4b03db6e125e29af712d')
work=""

cleanup() { if [ -n "$work" ]; then rm -rf "$work"; fi; }
fail() { echo "$*" >&2; exit 1; }
usage() {
    echo "Usage: bash gear.sh [--list | --dry-run] [au] [vst3] [clap]"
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
