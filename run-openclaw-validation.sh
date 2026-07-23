#!/usr/bin/env bash
# Run OpenClaw validation on the remote agent host via SSH
# Usage: ./run-openclaw-validation.sh user@host
# Prefers SSH key auth. If SSH_PASSWORD is set in .env, falls back to
# non-interactive password auth via ssh-askpass.sh (discouraged — see README).

REMOTE="${1:?usage: $0 user@host}"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "Connecting to $REMOTE and running OpenClaw validation..."
echo ""

# SSH_ASKPASS + DISPLAY allow non-interactive password auth (only used if
# key auth fails and SSH_PASSWORD is set in .env)
export SSH_ASKPASS="$SCRIPT_DIR/ssh-askpass.sh"
export DISPLAY=:0
chmod 700 "$SSH_ASKPASS" 2>/dev/null

ssh -o StrictHostKeyChecking=no -o ConnectTimeout=10 "$REMOTE" 'bash -s' < "$SCRIPT_DIR/openclaw-validate-remote.sh"
