#!/usr/bin/env bash
# Do everything from your workstation: apply Azure OpenAI config on the agent host via Tailscale SSH.
# Prereqs: Tailscale on both machines, SSH access to the agent host (key-based auth preferred).
# Usage: ./setup-azure-openai-remote.sh user@host   (or an alias from ~/.ssh/config)
# Set AZURE_OPENAI_API_KEY in this repo's .env (or export it) so the script can push it to the agent host.

set -e
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REMOTE_HOST="${1:?usage: $0 user@host}"
CONFIG_FRAGMENT="${SCRIPT_DIR}/remote-updates/azure-openai-config.json"

# Load .env (SSH_KEY_PATH, AZURE_OPENAI_API_KEY)
if [ -f "${SCRIPT_DIR}/.env" ]; then
  set -a
  source "${SCRIPT_DIR}/.env"
  set +a
fi
if [ -z "$AZURE_OPENAI_API_KEY" ]; then
  echo "Set AZURE_OPENAI_API_KEY in this repo's .env or export it, then re-run."
  exit 1
fi

# SSH key from .env: use as path, or under ~/.ssh/ if not absolute
SSH_IDENTITY=()
SSH_OPTS=(-o BatchMode=yes -o ConnectTimeout=15)
if [ -n "$SSH_KEY_PATH" ]; then
  if [[ "$SSH_KEY_PATH" == /* ]]; then
    KEY_PATH="$SSH_KEY_PATH"
  else
    KEY_PATH="$HOME/.ssh/$SSH_KEY_PATH"
  fi
  if [ -f "$KEY_PATH" ]; then
    SSH_IDENTITY=(-i "$KEY_PATH" -o IdentitiesOnly=yes)
  fi
fi

if [ ! -f "$CONFIG_FRAGMENT" ]; then
  echo "Missing $CONFIG_FRAGMENT"
  exit 1
fi

echo "Using SSH host: $REMOTE_HOST (Tailscale)"
[ -n "${SSH_IDENTITY[0]:-}" ] && echo "Using SSH key: ${SSH_IDENTITY[1]:-}"
echo "1. Merging Azure OpenAI config into remote ~/.clawdbot/clawdbot.json ..."

# Use sftp (no remote shell) to avoid .zshrc output breaking transfer
BATCH1=$(mktemp)
trap 'rm -f "$BATCH1" "$TMP_KEY" "$BATCH2"' EXIT
echo "put \"$CONFIG_FRAGMENT\" /tmp/azure-openai-config.json" > "$BATCH1"
echo "quit" >> "$BATCH1"
sftp "${SSH_OPTS[@]}" "${SSH_IDENTITY[@]}" -b "$BATCH1" "$REMOTE_HOST" || { echo "sftp failed. Check: SSH key (see .env SSH_KEY_PATH) exists and its public key is in the agent host's ~/.ssh/authorized_keys"; exit 1; }
ssh "${SSH_OPTS[@]}" "${SSH_IDENTITY[@]}" "$REMOTE_HOST" 'bash -s' << 'MERGE'
set -e
CONFIG="$HOME/.clawdbot/clawdbot.json"
FRAGMENT="/tmp/azure-openai-config.json"
if [ ! -f "$CONFIG" ]; then
  echo "Remote config not found: $CONFIG"
  exit 1
fi
BACKUP="${CONFIG}.bak.$(date +%s)"
cp "$CONFIG" "$BACKUP"
node -e "
const fs = require('fs');
function merge(a, b) {
  const o = { ...a };
  for (const k of Object.keys(b)) {
    if (b[k] != null && typeof b[k] === 'object' && !Array.isArray(b[k]) && a[k] != null && typeof a[k] === 'object') {
      o[k] = merge(a[k], b[k]);
    } else {
      o[k] = b[k];
    }
  }
  return o;
}
const current = JSON.parse(fs.readFileSync(process.env.HOME + '/.clawdbot/clawdbot.json', 'utf8'));
const azure = JSON.parse(fs.readFileSync('/tmp/azure-openai-config.json', 'utf8'));
fs.writeFileSync(process.env.HOME + '/.clawdbot/clawdbot.json', JSON.stringify(merge(current, azure), null, 2));
"
rm -f /tmp/azure-openai-config.json
echo "Backup: $BACKUP"
echo "Merged Azure OpenAI into $CONFIG"
MERGE

echo "2. Setting AZURE_OPENAI_API_KEY on the agent host (~/.zshrc) ..."
TMP_KEY=$(mktemp)
echo "export AZURE_OPENAI_API_KEY=\"$AZURE_OPENAI_API_KEY\"" > "$TMP_KEY"
BATCH2=$(mktemp)
echo "put \"$TMP_KEY\" /tmp/azure_key_line" > "$BATCH2"
echo "quit" >> "$BATCH2"
sftp "${SSH_OPTS[@]}" "${SSH_IDENTITY[@]}" -b "$BATCH2" "$REMOTE_HOST"
ssh "${SSH_OPTS[@]}" "${SSH_IDENTITY[@]}" "$REMOTE_HOST" 'touch ~/.zshrc; grep -v AZURE_OPENAI_API_KEY ~/.zshrc > ~/.zshrc.tmp; mv ~/.zshrc.tmp ~/.zshrc; cat /tmp/azure_key_line >> ~/.zshrc; rm -f /tmp/azure_key_line'

echo "3. Restarting clawd on the agent host ..."
ssh "${SSH_OPTS[@]}" "${SSH_IDENTITY[@]}" "$REMOTE_HOST" 'source ~/.zshrc 2>/dev/null; clawd restart 2>/dev/null || true'

echo "Done. All changes applied remotely via Tailscale. Primary model: azure-openai/gpt-5.2-chat"
