# Azure OpenAI setup for clawd on the agent host (all from your workstation)

Use your Azure-hosted OpenAI model instead of Anthropic. **Everything is done from your workstation** over Tailscale SSH—you never need to sit at the agent host.

## 1. Tailscale and SSH (one-time)

- **Agent host**: Tailscale installed and logged in.
- **Workstation**: Tailscale installed (same account), SSH key to the agent host.

Optionally add to `~/.ssh/config` on your **workstation**:

```
Host agent-host
    HostName <tailscale-ip>
    User $REMOTE_USER
    IdentityFile ~/.ssh/id_ed25519
```

Test: `ssh agent-host`.

## 2. API key on your workstation

Put your Azure API key in this repo’s `.env` (so the script can push it to the agent host):

```
AZURE_OPENAI_API_KEY=your-azure-api-key
```

(You can also `export AZURE_OPENAI_API_KEY=...` before running the script.)

## 3. Run the script (from your workstation)

From this repo on your **workstation**:

```bash
cd /path/to/agent-host-provisioning
chmod +x setup-azure-openai-remote.sh
./setup-azure-openai-remote.sh $REMOTE_USER@<tailscale-ip>
```

Or with an `~/.ssh/config` alias: `./setup-azure-openai-remote.sh agent-host`

The script (all via Tailscale SSH):

1. Merges Azure config into `~/.clawdbot/clawdbot.json` on the agent host (with backup)
2. Appends `export AZURE_OPENAI_API_KEY="..."` to the agent host’s `~/.zshrc` if not already there
3. Runs `clawd restart` on the agent host

No need to sit at the agent host.

## Config summary

| Item | Value |
|------|--------|
| Provider id | `azure-openai` |
| Model | `gpt-5.2-chat` |
| Base URL | `https://YOUR-RESOURCE.openai.azure.com/openai/v1` (edit `remote-updates/azure-openai-config.json` to your resource) |
| Env var on the agent host | `AZURE_OPENAI_API_KEY` (set by script from your .env) |

To revert: SSH to the agent host and restore `~/.clawdbot/clawdbot.json` from the `.bak.<timestamp>` file, then restart clawd.
