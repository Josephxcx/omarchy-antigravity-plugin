#!/usr/bin/env bash
set -e

echo "Installing Omarchy Antigravity (Pi) Usage Plugin..."

PLUGIN_DIR="$HOME/.config/omarchy/plugins/joseph.pi-usage"
BIN_DIR="$HOME/.local/bin"
REPO_RAW="https://raw.githubusercontent.com/Josephxcx/omarchy-antigravity-plugin/master"

mkdir -p "$PLUGIN_DIR" "$BIN_DIR"

if [ -d "plugin" ] && [ -d "bin" ]; then
    echo "Installing from local repository..."
    cp -r plugin/* "$PLUGIN_DIR/"
    cp bin/omarchy-pi-usage-fetch "$BIN_DIR/"
else
    echo "Downloading files from GitHub..."
    curl -fsSL "$REPO_RAW/plugin/BarWidget.qml" -o "$PLUGIN_DIR/BarWidget.qml"
    curl -fsSL "$REPO_RAW/plugin/Panel.qml" -o "$PLUGIN_DIR/Panel.qml"
    curl -fsSL "$REPO_RAW/plugin/manifest.json" -o "$PLUGIN_DIR/manifest.json"
    curl -fsSL "$REPO_RAW/bin/omarchy-pi-usage-fetch" -o "$BIN_DIR/omarchy-pi-usage-fetch"
fi

chmod +x "$BIN_DIR/omarchy-pi-usage-fetch"
ln -sf "$BIN_DIR/omarchy-pi-usage-fetch" "$BIN_DIR/omarchy-pi-usage"

echo "Installation complete!"
echo "Make sure $BIN_DIR is in your PATH."
echo "You can now add the widget to your Omarchy bar."
