#!/bin/bash

# --- PARAMETER HANDLING ---
DEFAULT_SERVER="http://server-ip-or-hostname:port"
DEFAULT_VERSION="1.16"

# Check if URL parameter is provided
if [ "$1" = "-h" ] || [ "$1" = "--help" ]; then
    echo "Usage: $0 [GLPI_SERVER_URL] [VERSION]"
    echo "  GLPI_SERVER_URL: The GLPI server URL (default: $DEFAULT_SERVER)"
    echo "  VERSION: GLPI Agent version to install (default: $DEFAULT_VERSION)"
    echo "  Examples:"
    echo "    $0"
    echo "    $0 https://glpi.example.com/"
    echo "    $0 https://192.168.1.100/glpi/ 1.15"
    echo "    $0 '' 1.17  # Use default server with custom version"
    exit 0
fi

# Set server URL from parameter or use default
if [ -n "$1" ] && [ "$1" != "" ]; then
    GLPI_SERVER_URL="$1"
    # Ensure URL ends with /
    if [[ "$GLPI_SERVER_URL" != */ ]]; then
        GLPI_SERVER_URL="${GLPI_SERVER_URL}/"
    fi
    echo "Using provided server URL: $GLPI_SERVER_URL"
else
    GLPI_SERVER_URL="$DEFAULT_SERVER"
    echo "Using default server URL: $GLPI_SERVER_URL"
fi

# Set version from parameter or use default
if [ -n "$2" ]; then
    AGENT_VERSION="$2"
    echo "Using provided version: $AGENT_VERSION"
else
    AGENT_VERSION="$DEFAULT_VERSION"
    echo "Using default version: $AGENT_VERSION"
fi

# --- CONFIGURATION ---
PKG_NAME="glpi-agent-x86_64.pkg"

# GitHub URL (Dynamic version)
PKG_URL="https://github.com/glpi-project/glpi-agent/releases/download/${AGENT_VERSION}/GLPI-Agent-${AGENT_VERSION}_x86_64.pkg"

# Paths
TEMP_DIR="/tmp/glpi_install"
INSTALL_DIR="/Applications/GLPI-Agent"
AGENT_CFG="${INSTALL_DIR}/etc/agent.cfg"
AGENT_BIN="${INSTALL_DIR}/bin/glpi-agent"

# --- STEPS ---

# 1. Prepare Temp Directory
echo "--- Starting Installation ---"
echo "Creating temp directory..."
mkdir -p "$TEMP_DIR"
cd "$TEMP_DIR" || exit 1

# 2. Download
echo "Downloading GLPI Agent (v${AGENT_VERSION})..."
# -L follows redirects (needed for GitHub)
curl -L -o "$PKG_NAME" "$PKG_URL"

if [ ! -s "$PKG_NAME" ]; then
    echo "CRITICAL ERROR: Download failed or file size is 0."
    exit 1
fi

# 3. Install
echo "Installing Package..."
sudo installer -pkg "$PKG_NAME" -target /

# 4. Configure (The Fix)
echo "Configuring Agent..."

if [ -f "$AGENT_CFG" ]; then
    # We append the server line to the end of the main config file
    # This ensures it overrides defaults
    echo "" | sudo tee -a "$AGENT_CFG" > /dev/null
    echo "# Configured by Auto-Script" | sudo tee -a "$AGENT_CFG" > /dev/null
    echo "server = ${GLPI_SERVER_URL}" | sudo tee -a "$AGENT_CFG"
    echo "Configuration written to: $AGENT_CFG"
else
    echo "ERROR: Config file not found at $AGENT_CFG"
    echo "Installation might have failed."
    exit 1
fi

# 5. Restart Service
echo "Restarting Service..."
SERVICE_PLIST=$(ls /Library/LaunchDaemons/ | grep glpi-agent.plist | head -n 1)

if [ -n "$SERVICE_PLIST" ]; then
    sudo launchctl unload "/Library/LaunchDaemons/${SERVICE_PLIST}" 2>/dev/null
    sudo launchctl load "/Library/LaunchDaemons/${SERVICE_PLIST}"
    echo "Service reloaded."
else
    echo "Warning: Service plist not found. You may need to reboot."
fi

# 6. Force Inventory (Using Full Path)
echo "Forcing immediate inventory..."
sleep 2

if [ -f "$AGENT_BIN" ]; then
    # Run the agent with the force flag
    sudo "$AGENT_BIN" --force
    echo "Inventory sent."
else
    echo "Warning: Binary not found at $AGENT_BIN"
fi

# 7. Cleanup
echo "Cleaning up temp files..."
cd /
rm -rf "$TEMP_DIR"

echo "--- Installation Complete! ---"
echo "You can check logs using: tail -f /var/log/glpi-agent.log"