# Omarchy Antigravity Agent Plugin

An Omarchy shell plugin that tracks and displays usage quotas for the Pi / Google AI Pro (Antigravity) models.

It fetches data directly from Google Cloud Code Assist REST API endpoints (using your Pi `auth.json` tokens) to compute remaining quotas, rolling limits, and reset countdowns.

## Features
- **Backend Fetcher:** Retrieves model quota buckets (Gemini, Claude, GPT) from Google Cloud Code Assist using Pi tokens.
- **Bar Widget:** A compact Omarchy bar widget displaying a percentage or ASCII progress bar.
- **Panel Overlay:** A detailed popup panel that displays individual model quotas, countdowns until the next limit reset, and exact ASCII bars.

## Installation

Run the provided installation script:

**One-line installation (no git clone required):**
```bash
curl -fsSL https://raw.githubusercontent.com/Josephxcx/omarchy-antigravity-plugin/master/install.sh | bash
```

**Manual Installation (via Git):**
```bash
git clone https://github.com/Josephxcx/omarchy-antigravity-plugin.git
cd omarchy-antigravity-plugin
./install.sh
```

## Setup

1. The plugin expects your Pi `auth.json` to be located at `~/.pi/agent/auth.json`.
2. The fetcher script (`omarchy-pi-usage-fetch`) will automatically look for `google` or `google-antigravity` OAuth credentials.
3. Ensure `~/.local/bin` is in your `PATH`.
4. Add the **Pi Usage** widget to your Omarchy bar via your Omarchy configuration.

## File Structure

- `plugin/`: Contains the QML components (`BarWidget.qml`, `Panel.qml`) and `manifest.json`.
- `bin/`: Contains the Python backend data fetcher script (`omarchy-pi-usage-fetch`).
