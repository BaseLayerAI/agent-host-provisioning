#!/usr/bin/env bash
# SSH_ASKPASS helper - echoes SSH_PASSWORD from .env
# Used by run-openclaw-validation.sh for non-interactive password auth.
# Key-based auth (SSH_KEY_PATH) is preferred — see README. Only set
# SSH_PASSWORD if you cannot install a key on the remote host.
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/.env" 2>/dev/null || true
printf '%s' "${SSH_PASSWORD}"
