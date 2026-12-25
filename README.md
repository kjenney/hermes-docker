# hermes-docker

Docker setup for the [hermes-agent](https://hub.docker.com/r/nousresearch/hermes-agent)
image, with the container joined to a Tailscale tailnet.

## Start

```sh
./launch.sh
```

This builds the `hermes` image (see `Dockerfile`), starts a `tailscaled`
sidecar (`docker-compose.yml`), and once the node has joined the tailnet runs
`hermes gateway run`.

- First start: `docker compose up` pauses until you approve the node at the
  login URL shown by `docker logs -f tailscale-init`.
- Non-interactive login: `TS_AUTHKEY=tla-... ./launch.sh`.
- Tailscale state lives in `/data/.hermes/tailscale`; the node stays joined
  across restarts.
- hermes is reachable at its tailnet IP (and on host ports 8642/9119 as
  before): `docker compose exec tailscaled tailscale status` for the IP.

## Manual (no Tailscale)

```sh
docker build -t hermes .
docker run -d \
  --name hermes \
  --restart unless-stopped \
  --add-host=host.docker.internal:host-gateway \
  -v /data/.hermes:/opt/data \
  -v /data/hermes/projects:/opt/data/projects \
  -v /data/hermes/scripts:/opt/data/scripts \
  -p 8642:8642 \
  -p 9119:9119 \
  -e HERMES_DASHBOARD=1 \
  hermes gateway run
```
