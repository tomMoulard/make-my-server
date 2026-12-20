# Hermes Agent

https://github.com/NousResearch/hermes-agent

Hermes Agent is an AI agent. It runs tools, scheduled jobs and chat gateways
for you. This stack runs one container, `hermes`. The gateway in this
container also serves the Webapp, the web interface of Hermes.

The Webapp is served at `hermes.${SITE}` through Traefik. Two logins protect
it:

1. The `basic_auth` middleware of Traefik, with the users in `USERS`.
2. The login of the Webapp, with `HERMES_DASHBOARD_USERNAME` and
   `HERMES_DASHBOARD_PASSWORD`.

The OpenAI-compatible API of Hermes listens on port `8642`. Traefik does not
expose it. Only the containers on the `srv` network can call it.

The image also has an older web dashboard, which `HERMES_DASHBOARD=1` starts.
Hermes deprecates it, so this stack does not use it.

## Set up the service

1. Set the login and the user of Hermes in `.env`:

   ```bash
   HERMES_DASHBOARD_USERNAME=me
   HERMES_DASHBOARD_PASSWORD=<a long random password>
   HERMES_DASHBOARD_SECRET=<the output of: openssl rand -base64 32>
   HERMES_GID=<the output of: id -g>
   HERMES_UID=<the output of: id -u>
   ```

   If `HERMES_DASHBOARD_PASSWORD` is empty, the Webapp does not start.

2. Start the service:

   ```bash
   docker-compose up -d hermes
   ```

3. Turn on the Webapp. See [Turn on the Webapp](#turn-on-the-webapp).

4. Open `https://hermes.${SITE}`. Sign in to Traefik, then to the Webapp.

5. Set your model provider and API keys. You can use the Webapp, or the
   command line in the container:

   ```bash
   docker-compose exec hermes hermes setup
   ```

## Turn on the Webapp

If `config.yaml` does not turn on the Webapp, the gateway does not serve it.
No environment variable turns it on. The Webapp must listen on all the interfaces
of the container, on port `9119`, because Traefik sends the traffic there.

1. Write the three values in `hermes/data/config.yaml`:

   ```bash
   docker-compose exec hermes hermes config set webapp.enabled true
   docker-compose exec hermes hermes config set webapp.host 0.0.0.0
   docker-compose exec hermes hermes config set webapp.port 9119
   ```

2. Restart the service:

   ```bash
   docker-compose restart hermes
   ```

The Webapp needs about 30 seconds to start. Until the Webapp starts, the
healthcheck fails and Traefik sends no traffic to the container.

## Move a local Hermes to this server

If Hermes already runs on your computer, with its data in `~/.hermes`, use
these steps. The data holds `config.yaml`, the API keys (`.env`), the
memories, the sessions and the scheduled jobs.

1. Stop the local container, so that the SQLite databases do not change during
   the copy:

   ```bash
   docker stop <local hermes container>
   ```

2. If the service runs on the server, stop it:

   ```bash
   docker-compose stop hermes
   ```

3. Copy the data to the `hermes/data/` folder of this repository on the server:

   ```bash
   rsync -avz --delete \
     --exclude '.venv/' --exclude 'venv/' --exclude 'lazy-packages/' \
     --exclude '.local/' --exclude '.cache/' \
     --exclude '*.lock' --exclude '*.pid' --exclude '*.sock' \
     ~/.hermes/ <server>:<path to make-my-server>/hermes/data/
   ```

   The excluded folders hold Python packages built for your computer. If your
   computer is an ARM Mac and the server is x86_64, these packages do not run
   on the server. When Hermes needs them, it installs them again. The lock,
   PID and socket files belong to the stopped process.

4. The copy belongs to your user on the server. Hermes runs as user
   `10000`, and it cannot write to these files. Set `HERMES_UID` and
   `HERMES_GID` in `.env` to the output of `id -u` and `id -g` on the
   server. Hermes then runs as your user.

5. On the server, start the service:

   ```bash
   docker-compose up -d hermes
   ```

6. If the copied `config.yaml` does not turn on the Webapp on port `9119`, do
   the steps in [Turn on the Webapp](#turn-on-the-webapp).

7. Make sure that the agent works on the server. Then delete the local
   container, or keep it stopped. Two gateways with the same chat accounts
   answer the same messages twice.

If `config.yaml` points to a service on your computer, for example
`localhost:11434` for Ollama, change it to an address that the server can
reach. On this server, Ollama is `http://ollama:11434`.

## Variables

| Variable                    | Default  | Description                                                      |
|-----------------------------|----------|------------------------------------------------------------------|
| `HERMES_DASHBOARD_PASSWORD` | (empty)  | The Webapp password. If empty, the Webapp does not start.        |
| `HERMES_DASHBOARD_SECRET`   | (empty)  | The key that signs the Webapp sessions. If empty, a restart ends the sessions. |
| `HERMES_DASHBOARD_USERNAME` | (empty)  | The Webapp user name.                                            |
| `HERMES_GID`                | (empty)  | The group ID that Hermes runs as. If empty, `10000`.             |
| `HERMES_IMAGE_VERSION`      | `latest` | The tag of the `nousresearch/hermes-agent` image.                |
| `HERMES_UID`                | (empty)  | The user ID that Hermes runs as. If empty, `10000`.              |

The login variables keep the `DASHBOARD` name of Hermes. The Webapp uses the
same login. These variables override the `dashboard.basic_auth` section of
`config.yaml`.

## Ports

This stack opens no port on the host. Traefik sends the web traffic to the
Webapp on port `9119`. The API listens on port `8642` inside the `srv`
network.

## Data

All the data of Hermes goes in `hermes/data/`, which is `HERMES_HOME`
(`/opt/data`) in the container. Git ignores this folder. To make a backup,
stop the service and copy the folder.

The files belong to `HERMES_UID`. If you change `HERMES_UID`, the image
gives the files of user `10000` to the new user when it starts.

## Update

```bash
docker-compose pull hermes
docker-compose up -d hermes
```

Further information is in the
[Hermes Agent documentation](https://github.com/NousResearch/hermes-agent).
