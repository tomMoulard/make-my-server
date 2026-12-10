# code-server

https://github.com/coder/code-server

code-server runs VS Code in the browser. It replaces the Theia service,
because the `theiaide/theia` image is archived (see issue #40).

This service uses the [linuxserver.io image](https://docs.linuxserver.io/images/docker-code-server/).
Traefik serves it at `code.${SITE}`.

## Authentication

code-server starts without its own password. The Traefik `basic_auth`
middleware protects it with the `USERS` credentials from `.env`. Do not
remove this middleware: a user of code-server can run any command in the
container and can write to your home directory.

## Variables

| Variable                     | Default         | Description                               |
| ---------------------------- | --------------- | ----------------------------------------- |
| `CODE_SERVER_IMAGE_VERSION`  | `4.150.0-ls383` | Tag of the linuxserver code-server image. |
| `CODE_SERVER_PGID`           | `1000`          | Group ID that code-server runs as.        |
| `CODE_SERVER_PUID`           | `1000`          | User ID that code-server runs as.         |
| `HOME`                       |                 | Host folder that code-server opens.       |
| `TZ`                         | `Europe/Paris`  | Time zone of the container.               |

Set `CODE_SERVER_PUID` and `CODE_SERVER_PGID` to the owner of `HOME`, so that
code-server can write your files.

## Data

- `code-server/config/`: the settings, the extensions and the shell history.
- `${HOME}`: your files, mounted at `/config/workspace`.

## Ports

code-server opens no port on the host. Traefik sends the traffic to port
`8443` of the container. This port uses HTTP, not HTTPS.
