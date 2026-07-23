# SSH Remote Access — Secure Setup Guide

Access your MacBook (Clawdbot host) via SSH from another WiFi network.

---

## Option A: Tailscale (Recommended — No Port Forwarding)

**Easiest and most secure.** Tailscale creates a private VPN; no router changes or exposed ports.

1. Install [Tailscale](https://tailscale.com) on your MacBook and your laptop/phone
2. Sign in with the same account on both
3. Your MacBook gets a Tailscale IP (e.g. `100.x.x.x`)
4. SSH from anywhere: `ssh $REMOTE_USER@100.x.x.x`

Clawdbot already supports Tailscale (`gateway.tailscale`). Enable it in `~/.clawdbot/clawdbot.json` if desired. Tailscale IPs work even when both devices are on different networks.

**Use Tailscale if:** You want minimal setup, no router config, and no ports exposed to the internet.

---

## Option B: Port Forwarding (Traditional)

Use this if you prefer not to use Tailscale or need plain SSH over the public internet.

---

## Overview

```
[You on coffee shop WiFi]  →  [Internet]  →  [Your router]  →  [MacBook <host-lan-ip>:22]
```

Your router must forward incoming SSH traffic to the MacBook’s local IP.

---

## Part 1: Security Hardening (Do This First)

### 1.1 SSH key–only auth (no passwords)

On your MacBook:

```bash
# Edit SSH config
sudo nano /etc/ssh/sshd_config
```

Set or ensure:

```
PasswordAuthentication no
PubkeyAuthentication yes
PermitRootLogin no
```

Restart SSH:

```bash
sudo systemsetup -setremotelogin on   # macOS: ensure remote login is on
# Or: sudo launchctl unload /System/Library/LaunchDaemons/ssh.plist
#     sudo launchctl load -w /System/Library/LaunchDaemons/ssh.plist
```

### 1.2 Use a non-default port (optional but recommended)

Reduces automated scans. Choose a port between 1024–65535 (e.g. `22222`):

**On MacBook** — edit `/etc/ssh/sshd_config`:

```
Port 22222
```

**Restart SSH**, then configure port forwarding to use `22222` instead of `22`.

### 1.3 Firewall

**macOS Firewall:**
- System Settings → Network → Firewall → On
- Allow incoming for “Remote Login” (SSH)

**Router firewall:**  
Keep enabled. Only allow the SSH port (22 or 22222) for your MacBook.

---

## Part 2: Port Forwarding on Your Router

1. Find your router’s admin page (often `192.168.1.1` or `192.168.0.1`).
2. Log in (admin/password, check router label or manual).
3. Open **Port Forwarding** / **Virtual Server** / **NAT** (varies by brand).
4. Add a rule:

| Field        | Value                              |
|-------------|-------------------------------------|
| External Port | `22` (or `22222` if you changed it) |
| Internal IP   | `<host-lan-ip>`                     |
| Internal Port | `22` (or `22222`)                   |
| Protocol      | TCP                                 |

5. Save and apply.

### 2.1 Your public IP

From any device on your home network:

```bash
curl -s ifconfig.me
```

Or visit [whatismyip.com](https://whatismyip.com).  
Note: this can change if your ISP uses dynamic IPs; consider a DDNS service if needed.

---

## Part 3: Connect from Another Network

### 3.1 From a machine with your SSH key

```bash
# If using default port 22:
ssh $REMOTE_USER@YOUR_PUBLIC_IP

# If using custom port 22222:
ssh -p 22222 $REMOTE_USER@YOUR_PUBLIC_IP
```

Replace `YOUR_PUBLIC_IP` with the result from Step 2.1.

### 3.2 Using the OpenClaw validation scripts

Set the remote host in your SSH config or scripts:

```bash
# In ~/.ssh/config (on the machine you're connecting FROM):
Host clawd-remote
    HostName YOUR_PUBLIC_IP
    User $REMOTE_USER
    Port 22222
    IdentityFile ~/.ssh/id_ed25519
```

Then:

```bash
ssh clawd-remote
```

### 3.3 Run validation from another network

From your laptop (on any WiFi):

```bash
cd /path/to/agent-host-provisioning
export SSH_ASKPASS="$(pwd)/ssh-askpass.sh"
export DISPLAY=:0
ssh -p 22222 $REMOTE_USER@YOUR_PUBLIC_IP "source ~/.zshrc && clawd status"
```

---

## Part 4: Optional — Dynamic DNS (If Your IP Changes)

If your home IP changes often:

1. Sign up for a free DDNS service (e.g. No-IP, DuckDNS).
2. Install their update client on your MacBook or router.
3. Use a hostname instead of the IP:

   ```bash
   ssh -p 22222 $REMOTE_USER@yourname.duckdns.org
   ```

---

## Security Checklist

- [ ] `PasswordAuthentication no` in sshd_config
- [ ] `PubkeyAuthentication yes`
- [ ] SSH key copied to MacBook (`ssh-copy-id`)
- [ ] Optional: non-default port (e.g. 22222)
- [ ] macOS firewall on, Remote Login allowed
- [ ] Router forwards only the SSH port to <host-lan-ip>

---

## Quick Reference

| Item        | Value                    |
|------------|---------------------------|
| MacBook IP | <host-lan-ip>            |
| SSH user   | $REMOTE_USER                |
| Default port | 22                     |
| Suggested port | 22222 (optional)     |
| Public IP  | Check with `curl ifconfig.me` from home |
