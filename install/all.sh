#!/bin/bash
# Everything — generated from published, free releases. No sudo; installs to your user plug-in folders.
# Default formats: AU, VST3 and CLAP (VST3 and CLAP on Linux). Examples: bash all.sh clap   /   bash all.sh --list
# On Linux it installs the plugins whose release has a Linux build and names the ones it skips.
# Every child installer is downloaded and SHA-256 checked before any installer runs.
# Each child also checks its release archive and safely replaces its own bundles.
# Installation stops on error; plugins installed earlier in the collection remain installed.
set -euo pipefail

collection='Everything'
plugin_count=15
names=('BRK - Sub Lattice' 'BRK - Autoloop' 'BRK - Feedline' 'BRK - Good Kick' 'BRK - Rampa' 'BRK - Zero Clip' 'BRK - Sonoscopeia' 'BRK - Hatch' 'Gear Tube' 'Gear Comp' 'Gear Exciter' 'BRK - Tine 73' 'BRK 3-03' 'BRK - Palmas' 'BRK - Sinabank')
versions=('1.7.1' '1.3.2' '1.6.1' '1.4.2' '1.3.2' '1.3.1' '1.1.1' '1.2.1' '0.1.4' '0.1.4' '0.1.4' '0.5.2' '0.2.2' '0.1.1' '0.1.1')
slugs=('sub-lattice' 'autoloop' 'feedline' 'good-kick' 'rampa' 'zero-clip' 'sonoscopeia' 'hatch' 'gear-tube' 'gear-comp' 'gear-exciter' 'tine73' 'brk-303' 'palmas' 'sinabank')
linux=(1 1 1 1 1 1 1 1 1 1 1 1 1 1 1)
urls=('https://github.com/barak007/brk-audio/releases/download/sub-lattice-v1.7.1/install.sh' 'https://github.com/barak007/brk-audio/releases/download/autoloop-v1.3.2/install.sh' 'https://github.com/barak007/brk-audio/releases/download/feedline-v1.6.1/install.sh' 'https://github.com/barak007/brk-audio/releases/download/good-kick-v1.4.2/install.sh' 'https://github.com/barak007/brk-audio/releases/download/rampa-v1.3.2/install.sh' 'https://github.com/barak007/brk-audio/releases/download/zero-clip-v1.3.1/install.sh' 'https://github.com/barak007/brk-audio/releases/download/sonoscopeia-v1.1.1/install.sh' 'https://github.com/barak007/brk-audio/releases/download/hatch-v1.2.1/install.sh' 'https://github.com/barak007/brk-audio/releases/download/gear-tube-v0.1.4/install.sh' 'https://github.com/barak007/brk-audio/releases/download/gear-comp-v0.1.4/install.sh' 'https://github.com/barak007/brk-audio/releases/download/gear-exciter-v0.1.4/install.sh' 'https://github.com/barak007/brk-audio/releases/download/tine73-v0.5.2/install.sh' 'https://github.com/barak007/brk-audio/releases/download/brk-303-v0.2.2/install.sh' 'https://github.com/barak007/brk-audio/releases/download/palmas-v0.1.1/install.sh' 'https://github.com/barak007/brk-audio/releases/download/sinabank-v0.1.1/install.sh')
checksums=('aff0e29f73d98539b5a9da2bccae49768f7a8e4b669c8be8d74a0774d10dcce2' 'f378cb4b73bec13c9d307503d0564b8134042eeae6144083faeeb7b62e8e6c88' '999869a2becaa1bef37a7f45a0d501d955e16bd8993f97cea325a18bca695393' '9ae975314cbb1749633e31757f776f52d3ec8bf9ff198b3899cf1489dd9c5349' 'af857b81e81a57e12613b8ce500fb67f032b827f86060dfcba6c2930fc34a67d' 'd461dfb96bd0bd0453b2d356011a7006617c81c17776bf0ec74b635dd9389741' '8c9ae481068579017cf83911ee744fc071aaa772cd85eeeafb648ecd32365610' 'b9d8e2399a129feafafc213c315e657380f0e480f8e6755d97949b8e308de488' '33d05434fcce540c613c7de81297b918605d3a90b2e51060096a1d3b9e818e7f' 'f00104f7e85ff51a2d2e7a484a8c9bed7c380cecb88028abccaf94119269222c' '453545fb92491aeab24034898c7575d66a826f614adf4b03db6e125e29af712d' '6b419f31adf73195f6b7fbe9550b0960079130ae0611742e0a64d5358b9430aa' 'd86188c2527f2695e7875c58ae488c4bb91f6282766e93553c2adc4fa83d33d5' '3448c84eded30e1d559134ad1c00e2d3a67088ddf3bd8b887be1ea7980409db8' '232635339339f36b842b9f013ff745d5fc77636d46c5693831a4db45d3d24e9e')
work=""

cleanup() { if [ -n "$work" ]; then rm -rf "$work"; fi; }
fail() { echo "$*" >&2; exit 1; }
usage() {
    echo "Usage: bash all.sh [--list | --dry-run] [au] [vst3] [clap]"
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
