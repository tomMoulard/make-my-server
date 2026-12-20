#!/bin/sh
# Start the OpenClaw gateway behind Traefik.
set -eu

# OpenClaw reads the client address from X-Forwarded-For only when the
# request comes from a trusted proxy. The container is on the srv network
# only, so the subnet of its interface is the subnet of Traefik. A wider
# range, for example 192.168.0.0/16, also holds the LAN clients, and the
# gateway then refuses their requests.
OPENCLAW_TRUSTED_PROXY="$(node -p "Object.values(require('os').networkInterfaces())
  .flat().find((i) => i.family === 'IPv4' && !i.internal).cidr")"
export OPENCLAW_TRUSTED_PROXY

# OpenClaw writes to its configuration, so the seed is copied once.
config=/home/node/.openclaw/openclaw.json
if [ ! -f "$config" ]; then
  cp /home/node/conf/openclaw.json "$config"
fi

exec node dist/index.js gateway --port 18789
