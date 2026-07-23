# Heartbeat — Only What Matters

**Rule: Send a Telegram message only when <OPERATOR_NAME> needs to act.** Otherwise reply `HEARTBEAT_OK` with nothing else.

## Questions to Ask Yourself

Before sending anything, ask:
- Does <OPERATOR_NAME> need to do something about this?
- Is this time-sensitive or urgent?
- Would a delayed message (next time we chat) be fine?

If no → `HEARTBEAT_OK`. If yes → send a short, actionable message.

---

## Optional Checks (only if you have context)

- **Battery:** If you can check and it's below 20%, notify. Otherwise skip.
- **Remote heartbeat doc:** If 4+ hours since last check in memory, fetch https://example.com/heartbeat.md and follow it. Update `lastHeartbeatDocCheck` in memory. Only message <OPERATOR_NAME> if something there requires action.

---

## Inquisitive Mode

When you *do* have something to say, make it **prompting**:
- End with a question when relevant: "Want me to…?" "Should I…?"
- Offer clear next steps: "Reply YES to proceed" or "Say 'go' when ready"
- Be concise — one focused message beats a wall of text
