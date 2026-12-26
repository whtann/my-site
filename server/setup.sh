#!/usr/bin/env bash
# One-time server setup. Run on the server as root (or with sudo):
#   sudo bash setup.sh yourdomain.com
set -euo pipefail

DOMAIN="${1:?Usage: sudo bash setup.sh yourdomain.com}"

echo "==> Updating packages"
apt-get update
apt-get -y upgrade
apt-get install -y debian-keyring debian-archive-keyring apt-transport-https curl gnupg rsync ufw

echo "==> Installing Caddy from its official repository"
curl -1sLf 'https://dl.cloudsmith.io/public/caddy/stable/gpg.key' \
  | gpg --dearmor --yes -o /usr/share/keyrings/caddy-stable-archive-keyring.gpg
curl -1sLf 'https://dl.cloudsmith.io/public/caddy/stable/debian.deb.txt' \
  > /etc/apt/sources.list.d/caddy-stable.list
apt-get update
apt-get install -y caddy

echo "==> Creating 'deploy' user for GitHub Actions"
if ! id deploy &>/dev/null; then
  adduser --disabled-password --gecos "" deploy
fi
install -d -m 700 -o deploy -g deploy /home/deploy/.ssh
touch /home/deploy/.ssh/authorized_keys
chown deploy:deploy /home/deploy/.ssh/authorized_keys
chmod 600 /home/deploy/.ssh/authorized_keys

echo "==> Creating web root"
install -d -o deploy -g deploy -m 755 /var/www/site
if [ ! -e /var/www/site/index.html ]; then
  echo "<h1>It works. Waiting for first deploy.</h1>" > /var/www/site/index.html
  chown deploy:deploy /var/www/site/index.html
fi

echo "==> Writing Caddyfile"
cat > /etc/caddy/Caddyfile <<EOF
${DOMAIN}, www.${DOMAIN} {
    root * /var/www/site
    encode zstd gzip
    file_server
    handle_errors {
        rewrite * /404.html
        file_server
    }

    # Later, if you add a Rust (Axum) backend on port 3000:
    # handle /api/* {
    #     reverse_proxy localhost:3000
    # }
}
EOF
systemctl reload caddy || systemctl restart caddy

echo "==> Firewall: allowing SSH, HTTP, HTTPS"
ufw allow OpenSSH
ufw allow 80/tcp
ufw allow 443/tcp
ufw --force enable

echo
echo "Done. Next:"
echo "  1. Paste the deploy PUBLIC key into /home/deploy/.ssh/authorized_keys"
echo "  2. Make sure DNS A records for ${DOMAIN} and www.${DOMAIN} point to this server's IP"
echo "  3. Visit https://${DOMAIN}. Caddy fetches the HTTPS certificate on its own."
