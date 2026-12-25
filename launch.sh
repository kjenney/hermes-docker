#!/bin/sh
# Launch Hermes + Tailscale via docker compose.
#
#   ./launch.sh                    build (if needed) and start the stack
#   TS_AUTHKEY=tla-... ./launch.sh non-interactive Tailscale login
#
# First start: `docker compose up` pauses until you open the Tailscale login
# URL (docker logs -f tailscale-init) and approve the node; hermes starts as
# soon as the join completes.
set -eu

export HERMES_UID="$(id -u)"
export HERMES_GID="$(id -g)"

cd "$(dirname "$0")"

# Pull latest Hermes image
docker pull nousresearch/hermes-agent:latest

# Tailscale state/socket dir, shared by the tailscaled and hermes containers.
mkdir -p /data/.hermes/tailscale
chown "${HERMES_UID}:${HERMES_GID}" /data/.hermes/tailscale

# Remove a legacy `docker run` container if one is still around.
docker rm -f hermes tailscaled 2>/dev/null || true
docker compose down --remove-orphans --timeout 10 2>/dev/null || true

echo "Starting Hermes + Tailscale (first run: watch for the login URL with docker logs -f tailscale-init) ..."
docker compose up -d --build

echo
echo "Hermes + Tailscale stack is up."
echo "  tailnet status:  docker compose exec tailscaled tailscale status"
echo "  tailnet login:   docker logs -f tailscale-init"
