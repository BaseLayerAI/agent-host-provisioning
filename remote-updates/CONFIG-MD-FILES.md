# Config & MD Files (Remote: ~/clawd and ~/.clawdbot)

## Workspace MD files (~/clawd/)

| File | Purpose |
|------|---------|
| **HEARTBEAT.md** | Heartbeat tasks; agent reads this during periodic polls. Updated to "only what matters" + inquisitive prompts. |
| **AGENTS.md** | Agent behavior, memory, tools, heartbeat rules. Heartbeat section updated to quality-over-quantity. |
| **SOUL.md** | Agent identity/personality |
| **USER.md** | Who you're helping (<OPERATOR_NAME>) |
| **IDENTITY.md** | Agent identity details |
| **MEMORY.md** | Long-term curated memories |
| **TOOLS.md** | Local notes for skills (camera names, SSH, etc.) |
| **README.md** | Workspace overview |

## Config JSON (~/.clawdbot/)

| File | Purpose |
|------|---------|
| **clawdbot.json** | Main config. Heartbeat settings: every=1h, target=telegram, ackMaxChars=500. |
| **agents/main/agent/auth-profiles.json** | API keys, OAuth profiles |
| **cron/jobs.json** | Cron job definitions |

## Changes made

- **HEARTBEAT.md**: Rule = send only when <OPERATOR_NAME> needs to act; questions to ask; inquisitive mode (prompts, next steps).
- **AGENTS.md**: Heartbeat section rewritten to "Quality Over Quantity"; send vs don't send; removed verbose check lists.
- **clawdbot.json**: heartbeat.every=1h, heartbeat.target=telegram, heartbeat.ackMaxChars=500, custom prompt.
