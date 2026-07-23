#!/bin/bash
# Install Tailscale on a Mac (e.g. the agent host). Prompts for sudo password.

set -e
export PATH="/opt/homebrew/bin:/usr/local/bin:$PATH"

if [ -d "/Applications/Tailscale.app" ]; then
  echo "Tailscale already installed. Opening app..."
  open -a Tailscale 2>/dev/null || true
  echo "Finish setup: log in via the menu bar, then note the host's Tailscale IP."
  exit 0
fi

echo "Installing Tailscale..."
brew install --cask tailscale
open -a Tailscale 2>/dev/null || true
echo "Complete setup: System Settings (if prompted) → Log in via menu bar → Note your Tailscale IP"
