#!/usr/bin/env bash
# OpenClaw/Clawdbot Remote Validation Script
# Run this ON THE REMOTE agent host after SSH
# Or drive it from your workstation: ./run-openclaw-validation.sh user@host

# Source shell profile so clawd/clawdbot and node are in PATH
source ~/.zshrc 2>/dev/null || source ~/.bashrc 2>/dev/null || true

# Use clawd (Clawdbot) or openclaw - same CLI
CLI="clawd"
command -v clawd >/dev/null 2>&1 || command -v clawdbot >/dev/null 2>&1 || CLI="openclaw"

echo "=== OpenClaw/Clawdbot Validation ==="
echo ""

echo "--- 1. Host ---"
uname -a
echo ""

echo "--- 2. status ---"
$CLI status 2>&1 || true
echo ""

echo "--- 3. health ---"
$CLI health 2>&1 || true
echo ""

echo "--- 4. gateway status ---"
$CLI gateway status 2>&1 || true
echo ""

echo "--- 5. doctor ---"
$CLI doctor 2>&1 || true
echo ""

echo "--- 6. Port 18789 check ---"
lsof -nP -iTCP:18789 -sTCP:LISTEN 2>&1 || echo "(nothing listening)"
echo ""

echo "--- 7. logs (last 30 lines) ---"
$CLI logs --limit 30 2>&1 || tail -30 /tmp/openclaw/openclaw-*.log 2>/dev/null || tail -30 ~/.clawdbot/*.log 2>/dev/null || echo "(no logs)"
echo ""

echo "--- 8. skills list ---"
$CLI skills list 2>&1 || true
echo ""

echo "--- 9. channels ---"
$CLI channels 2>&1 || true
echo ""

echo "--- 10. models ---"
$CLI models 2>&1 || true
echo ""

echo "--- 11. Config check ---"
for cfg in ~/.openclaw/openclaw.json ~/.clawdbot/clawdbot.json; do
  if [ -f "$cfg" ]; then
    echo "Config: $cfg (first 50 lines):"
    head -50 "$cfg"
    break
  fi
done
[ ! -f ~/.openclaw/openclaw.json ] && [ ! -f ~/.clawdbot/clawdbot.json ] && echo "No config found (using defaults)"
echo ""

echo "=== Validation complete ==="
