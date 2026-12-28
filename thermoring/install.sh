#!/bin/sh
# Installs ThermoRing for the current user, without root: https://brunodarshan.com.br/thermoring
set -eu
url=${THERMORING_URL:-https://github.com/brunodarshan/thermoring/releases/latest/download}
file=ThermoRing-x86_64.AppImage

fail() { echo "ThermoRing: $1" >&2; exit 1; }
[ "$(uname -s)-$(uname -m)" = Linux-x86_64 ] || fail "only 64-bit (x86_64) Linux is supported."
[ "$(id -u)" != 0 ] || fail "run this as your own user, without sudo."
command -v sha256sum >/dev/null || fail "sha256sum is required."
if command -v curl >/dev/null; then get() { curl -fL --progress-bar -o "$2" "$1"; }
elif command -v wget >/dev/null; then get() { wget -q -O "$2" "$1"; }
else fail "curl or wget is required."; fi

# Not /tmp: some systems do not allow running programs from there.
mkdir -p "$HOME/.cache"
folder=$(mktemp -d "$HOME/.cache/thermoring.XXXXXX")
trap 'rm -rf "$folder"' EXIT
trap 'exit 1' INT TERM
cd "$folder"
get "$url/$file" "$file" || fail "download failed."
get "$url/$file.sha256" "$file.sha256" || fail "download failed."
sha256sum -c "$file.sha256" >/dev/null || fail "the download is damaged; try again."
chmod +x "$file"
"./$file" --install

if [ -n "${DISPLAY:-}${WAYLAND_DISPLAY:-}" ]; then
    cd "$HOME"
    nohup "$HOME/.local/bin/ThermoRing.AppImage" >/dev/null 2>&1 &
fi
