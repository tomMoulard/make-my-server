# OpenClaw

https://openclaw.ai/

OpenClaw is a personal AI agent. It answers you in its web app and in chat
channels such as Telegram or Discord, and it runs tasks with tools. This stack
runs one container, `openclaw`, the OpenClaw gateway. The gateway serves its
web app at `openclaw.${SITE}` through Traefik.

The gateway asks for a shared token (the gateway token). For this reason, it
does not use the `basic_auth` middleware. Each new browser also needs a
one-time approval (device pairing).

## Set up the service

1. Make a gateway token and set it as `OPENCLAW_GATEWAY_TOKEN` in `.env`:

   ```bash
   openssl rand -hex 24
   ```

2. Set the API key of your model provider in `.env`, for example
   `OPENCLAW_ANTHROPIC_API_KEY`.

3. Make the data folders and give them to the user of the image, uid `1000`:

   ```bash
   mkdir -p openclaw/auth openclaw/data
   sudo chown 1000:1000 openclaw/auth openclaw/data
   ```

4. Start the service:

   ```bash
   docker-compose up -d openclaw
   ```

5. Open `https://openclaw.${SITE}` and paste the gateway token in the login
   form.

6. Approve the browser. List the pending requests, then approve yours:

   ```bash
   docker-compose exec openclaw node dist/index.js devices list
   docker-compose exec openclaw node dist/index.js devices approve <requestId>
   ```

7. In the web app, open Settings, then Models, and select a model.

If `OPENCLAW_GATEWAY_TOKEN` is empty, the gateway does not start and its
healthcheck fails.

## Variables

| Variable                     | Default  | Description                                          |
|------------------------------|----------|------------------------------------------------------|
| `OPENCLAW_ANTHROPIC_API_KEY` | (empty)  | The Anthropic API key. OpenClaw reads it as `ANTHROPIC_API_KEY`. |
| `OPENCLAW_GATEWAY_TOKEN`     | (empty)  | The token of the web app login. Required.            |
| `OPENCLAW_IMAGE_VERSION`     | `latest` | The tag of the `ghcr.io/openclaw/openclaw` image.    |
| `OPENCLAW_OPENAI_API_KEY`    | (empty)  | The OpenAI API key. OpenClaw reads it as `OPENAI_API_KEY`. |

To use a local model, start the `ollama` service. OpenClaw reaches it at
`http://ollama:11434` on the `srv` network.

## Configuration

On the first start, `conf/start.sh` copies `conf/openclaw.json` to
`data/openclaw.json`. After that, OpenClaw reads and writes
`data/openclaw.json` only. The web app and the `config` command change this
file:

```bash
docker-compose exec openclaw node dist/index.js config get gateway
```

The seed configuration sets two values for Traefik:

- `gateway.publicOrigin`: `https://openclaw.${SITE}`. The gateway accepts the
  web app from this origin only.
- `gateway.trustedProxies`: the subnet of the `srv` network. The gateway
  reads the client address from the `X-Forwarded-For` header of Traefik.
  `conf/start.sh` finds this subnet on each start.

Do not set a wider range, for example `192.168.0.0/16`. If a client address
is in a trusted range, the gateway refuses the request.

## Ports

This stack opens no port on the host. Traefik sends the web traffic to the
gateway on port `18789`.

## Data

The configuration, the sessions and the agent workspace go in
`openclaw/data/`. The login profiles of the model providers go in
`openclaw/auth/`. Git ignores both folders.

## Memory

The gateway needs about 1 GB of RAM.

Further information is in the
[OpenClaw documentation](https://docs.openclaw.ai/install/docker).
