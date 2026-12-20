#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" &>/dev/null && pwd)"

NERD_FONT_SRC="https://github.com/ryanoasis/nerd-fonts/releases/download/v3.5.1/IosevkaTerm.zip"
NERD_FONT_DST="/tmp/IosevkaTerm.zip"
NERD_FONT_DIR="$HOME/.local/share/fonts/IosevkaTermNerdFont"

SRC="$SCRIPT_DIR/starship.toml"
DST="$HOME/.config/starship.toml"

echo -e "dfault-starship.rs Installation [START]\n"

echo "Checking for IosevkaTermNerdFornt..."
if [ -d "$NERD_FONT_DIR" ]; then
	echo "- IosevkaTermNerdFont already installed in $NERD_FONT_DIR"
else
	echo "- installing Nerd Font $NERD_FONT_SRC to $NERD_FONT_DIR"

	echo "- creating $NERD_FONT_DIR"
	mkdir -p $NERD_FONT_DIR

	echo "- downloading $NERD_FONT_SRC"
	if command -v curl >/dev/null; then
		curl -fsSL "$NERD_FONT_SRC" -o "$NERD_FONT_DST"
	elif command -v wget >/dev/null; then
		wget -qO "$NERD_FONT_DST" "$NERD_FONT_SRC"
	else
		echo "need curl or wget" >&2
		exit 1
	fi

	echo "- unpacking font files to $NERD_FONT_DIR"
	unzip "$NERD_FONT_DST" -d "$NERD_FONT_DIR"
fi

echo "Checking if starship is present..."
if command -v starship >/dev/null 2>&1; then
	echo "- starship found"
else
	echo "starship not found, installing from https://starship.rs" >&2
	curl -sS https://starship.rs/install.sh | sh
fi

echo "Checking for starship.toml..."
mkdir -p "$HOME/.config"

# Check for the existence of DST (-L also catches broken symlinks)
if [[ -e "$DST" || -L "$DST" ]]; then
	echo "- starship.toml found"
	rm -rf "$DST"
	ln -s "$SRC" "$DST"
	echo "- replaced $DST with symlink to $SRC"
else
	echo "- starship.toml not found"
	ln -s "$SRC" "$DST"
	echo "- created symlink $DST -> $SRC"
fi

echo -e "\ndfault-starship.rs Installation [END]"
