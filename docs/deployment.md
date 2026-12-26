# Deployment: one-time setup

NOTE TO SELF FOR HOW I SET UP INITIAL DEPLOYMENT

## 1. DNS
At domain registrar, add:
- `A` record, `@`, pointing to IP
- `A` record, `www`, pointing to the same IP

## 2. Server
Copy the setup script to the VPS and run it:
```bash
scp server/setup.sh root@VPS_IP:~
ssh root@VPS_IP
sudo bash setup.sh domain.com
```
This installs Caddy, creates a `deploy` user and `/var/www/site`, writes the Caddyfile and turns on the firewall (SSH/80/443).

## 3. Deploy key (on the dev computer)
```bash
ssh-keygen -t ed25519 -f deploy_key -N "" -C "github-deploy"
```
- Put the contents of **`deploy_key.pub`** (public) into `/home/deploy/.ssh/authorized_keys` on the server.
- Put the contents of **`deploy_key`** (private) into a GitHub secret, then delete the local copy.

## 4. GitHub repo
Create a repo, push this folder to it and add three secrets (Settings → Secrets and variables → Actions):

| Secret | Value |
| `DEPLOY_KEY` | contents of the private `deploy_key` file |
| `DEPLOY_HOST` | VPS IP or domain |
| `DEPLOY_USER` | `deploy` |
