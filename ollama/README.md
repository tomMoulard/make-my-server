# Ollama and Open WebUI

https://ollama.com/

https://openwebui.com/

Ollama runs large language models on your server. Open WebUI is a chat
interface for these models. This stack runs two containers:

- `ollama`: the model server. It listens on port `11434` on the `srv` network
  only.
- `ollama-webui`: the chat interface, served at `chat.${SITE}` through Traefik.

The Ollama API has no authentication. For this reason, Traefik does not expose
it. Only Open WebUI and the other containers on the `srv` network can call it.

Open WebUI has its own login. For this reason, it does not use the
`basic_auth` middleware.

## Set up the service

1. Start the service:

   ```bash
   docker-compose up -d ollama ollama-webui
   ```

2. Open `https://chat.${SITE}` and create an account. The first account
   becomes the administrator.

3. Download a model:

   ```bash
   docker-compose exec ollama ollama pull llama3.2
   ```

   You can also download a model from the Open WebUI administration panel.

## Variables

| Variable                     | Default  | Description                                                   |
|------------------------------|----------|---------------------------------------------------------------|
| `OLLAMA_IMAGE_VERSION`       | `latest` | The tag of the `ollama/ollama` image.                         |
| `OLLAMA_KEEP_ALIVE`          | `5m`     | The time that an idle model stays in memory.                  |
| `OLLAMA_WEBUI_ENABLE_SIGNUP` | `false`  | Set to `true` to let other people create an account.          |
| `OLLAMA_WEBUI_IMAGE_VERSION` | `main`   | The tag of the `ghcr.io/open-webui/open-webui` image.         |
| `OLLAMA_WEBUI_SECRET_KEY`    | (empty)  | The key that signs the login tokens. If empty, Open WebUI makes one. |

If `OLLAMA_WEBUI_ENABLE_SIGNUP` is `false`, only the first account can sign
up. After that, the administrator adds the other users.

## Ports

This stack opens no port on the host. Traefik sends the web traffic to Open
WebUI on port `8080`. Ollama listens on port `11434` inside the `srv` network.

## Data

The models go in `ollama/models/`. The Open WebUI database and files go in
`ollama/webui/`. Git ignores both folders.

## GPU

The stack uses the CPU. A model runs faster on a GPU. To use an NVIDIA GPU,
install the NVIDIA Container Toolkit on the host. Then add this to the `ollama`
service:

```yaml
deploy:
  resources:
    reservations:
      devices:
        - capabilities: ['gpu']
          count: 'all'
          driver: 'nvidia'
```

## Memory

Open WebUI needs about 1 GB of RAM. A small model needs 2 GB to 4 GB
more.

Further information is in the
[Ollama documentation](https://github.com/ollama/ollama/tree/main/docs) and the
[Open WebUI documentation](https://docs.openwebui.com/).
