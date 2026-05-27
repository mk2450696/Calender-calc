#!/bin/sh
set -e

# ─── Configuration Parameters ──────────────────────────────────────────────────
if [ -z "$CALENDAR_KEY" ]; then
  CALENDAR_KEY=$(cat /proc/sys/kernel/random/uuid)
fi

CALENDAR_ROUTE="${CALENDAR_ROUTE:-/events}"

# ─── Generate Nginx Server Configuration ──────────────────────────────────────
cat > /etc/nginx/http.d/default.conf << EOF
server {
    listen 7860 default_server;
    listen [::]:7860 default_server;
    root /app/www;
    index index.html;
    server_name _;
    location / {
        try_files \$uri \$uri/ =404;
    }
    location ${CALENDAR_ROUTE} {
        proxy_redirect off;
        proxy_pass http://127.0.0.1:10000;
        proxy_http_version 1.1;
        proxy_set_header Upgrade \$http_upgrade;
        proxy_set_header Connection "upgrade";
        proxy_set_header Host \$http_host;
        proxy_set_header X-Real-IP \$remote_addr;
        proxy_set_header X-Forwarded-For \$proxy_add_x_forwarded_for;
    }
}
EOF

# ─── Generate Internal Backend Configuration ──────────────────────────────────
# Setting loglevel to "none" stops the application engine from generating logs
cat > /app/config.json << EOF
{
  "log": {
    "loglevel": "none"
  },
  "inbounds": [
    {
      "port": 10000,
      "listen": "127.0.0.1",
      "protocol": "vless",
      "settings": {
        "clients": [
          {
            "id": "${CALENDAR_KEY}",
            "level": 0
          }
        ],
        "decryption": "none"
      },
      "streamSettings": {
        "network": "ws",
        "security": "none",
        "wsSettings": {
          "path": "${CALENDAR_ROUTE}",
          "headers": {}
        }
      }
    }
  ],
  "outbounds": [
    {
      "protocol": "freedom",
      "tag": "direct",
      "settings": {}
    }
  ]
}
EOF

# ─── Generic Console Log ──────────────────────────────────────────────────────
# Only these standard lines will appear in your public Space logs
echo "========================================="
echo "Starting Calendar Web Application..."
echo "Status: Active"
echo "Listening on port: 7860"
echo "========================================="

# Set environment variables and start services
export XRAY_LOCATION_ASSET="/usr/local/share/xray"

# Run Nginx in the background (sends its own operational logs away from stdout)
nginx

# Execute the backend core while sending all stdout (1) and stderr (2) to /dev/null
exec /usr/local/bin/xray run -config /app/config.json > /dev/null 2>&1