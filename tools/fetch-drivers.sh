#!/bin/bash
# Adds the three files this repository does not redistribute to EFI/OC, from their official sources.
# Every download is checked against a fixed SHA-256 before it is used.
#
# Usage: tools/fetch-drivers.sh [folder]
#   folder  optional: a folder that already holds the files (for example downloaded in a browser).
#           Files found there are used, the others are downloaded.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
OC="$ROOT/EFI/OC"
LOCAL="${1:-}"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

BCM=SimpleBCM-v1.2.1-RELEASE.zip
HDA=SimpleHDA-Tahoe-v1.0.2-RELEASE.zip
HFS=HfsPlus.efi

sha256() {
	if command -v shasum >/dev/null; then shasum -a 256 "$1"; else sha256sum "$1"; fi | cut -d' ' -f1
}

# get NAME URL SHA256
get() {
	if [ -n "$LOCAL" ] && [ -f "$LOCAL/$1" ]; then
		echo "Using $LOCAL/$1"
		cp "$LOCAL/$1" "$TMP/$1"
	else
		echo "Downloading $1"
		curl -fL --retry 2 --progress-bar -o "$TMP/$1" "$2"
	fi
	local sum
	sum="$(sha256 "$TMP/$1")"
	if [ "$sum" != "$3" ]; then
		echo "error: SHA-256 of $1 is $sum, expected $3. Nothing was changed." >&2
		exit 1
	fi
}

# unpack ZIP KEXT: extract the archive and print where the kext is
unpack() {
	local dir="$TMP/unpacked-$1" found
	mkdir "$dir"
	unzip -q "$TMP/$1" -d "$dir"
	found="$(find "$dir" -type d -name "$2" -not -path '*__MACOSX*' | head -n 1)"
	if [ -z "$found" ] || [ ! -f "$found/Contents/Info.plist" ]; then
		echo "error: $2 not found in $1. Nothing was changed." >&2
		exit 1
	fi
	echo "$found"
}

[ -f "$OC/config.plist" ] || { echo "error: $OC/config.plist not found" >&2; exit 1; }

get "$BCM" "https://github.com/laobamac/SimpleBCM/releases/download/v1.2.1/$BCM" \
	3fbe9243616734291c22a6b2d19fe4f8d91f759c81d83839e984fad3b0fbf245
get "$HDA" "https://github.com/laobamac/SimpleHDA/releases/download/v1.0.2/$HDA" \
	4e24a54ea58bc8196c517bd415b263313512832b6e28c455b97e18490a6230f0
get "$HFS" "https://raw.githubusercontent.com/acidanthera/OcBinaryData/c2a98980d30e39a571a2843ab26aa8d2b9188094/Drivers/$HFS" \
	a55b5fff36578864ba6792c4c6369c71f6f35b61dd5a853ddf8583cd36c31d8f

BCM_KEXT="$(unpack "$BCM" SimpleBCM.kext)"
HDA_KEXT="$(unpack "$HDA" SimpleHDA.kext)"

rm -rf "$OC/Kexts/SimpleBCM.kext" "$OC/Kexts/SimpleHDA.kext"
cp -R "$BCM_KEXT" "$HDA_KEXT" "$OC/Kexts/"
cp "$TMP/$HFS" "$OC/Drivers/$HFS"

echo
echo "Done. EFI/OC now has all drivers that config.plist lists."
if grep -q 'W00000000001' "$OC/config.plist"; then
	echo "Next: put your own SMBIOS values into EFI/OC/config.plist (see README). The current ones are placeholders."
fi
