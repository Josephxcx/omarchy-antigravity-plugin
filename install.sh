#!/usr/bin/env bash
set -e

echo "Installing Omarchy Antigravity (Pi) Usage Plugin..."

PLUGIN_DIR="$HOME/.config/omarchy/plugins/joseph.pi-usage"
BIN_DIR="$HOME/.local/bin"

# Create directories
mkdir -p "$PLUGIN_DIR"
mkdir -p "$BIN_DIR"

# Install Plugin UI
echo "Copying QML plugin files to $PLUGIN_DIR..."
cp -r plugin/* "$PLUGIN_DIR/"

# Install Backend Fetcher
echo "Copying backend fetcher to $BIN_DIR..."
cp bin/omarchy-pi-usage-fetch "$BIN_DIR/"
chmod +x "$BIN_DIR/omarchy-pi-usage-fetch"

# Create symlink if desired (matches original setup)
ln -sf "$BIN_DIR/omarchy-pi-usage-fetch" "$BIN_DIR/omarchy-pi-usage"

echo "Installation complete!"
echo "Make sure $BIN_DIR is in your PATH."
echo "You can now add the widget to your Omarchy bar."
