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
container and can write to the workspace folder.

## Variables

| Variable                     | Default         | Description                               |
| ---------------------------- | --------------- | ----------------------------------------- |
| `CODE_SERVER_IMAGE_VERSION`  | `4.150.0-ls383` | Tag of the linuxserver code-server image. |
| `CODE_SERVER_PGID`           | `1000`          | Group ID that code-server runs as.        |
| `CODE_SERVER_PUID`           | `1000`          | User ID that code-server runs as.         |
| `CODE_SERVER_WORKSPACE`      | `./workspace`   | Host folder that code-server opens.       |
| `TZ`                         | `Europe/Paris`  | Time zone of the container.               |

Set `CODE_SERVER_PUID` and `CODE_SERVER_PGID` to the owner of
`CODE_SERVER_WORKSPACE`, so that code-server can write your files.

On each start, the image changes the owner of the `CODE_SERVER_WORKSPACE`
folder itself to `CODE_SERVER_PUID:CODE_SERVER_PGID`. It does not change the
files in it. Do not set `CODE_SERVER_WORKSPACE` to your home directory or to
another folder that other users need. If the owner changes, these users can
lose access to it.

## Data

- `code-server/config/`: the settings, the extensions and the shell history.
- `code-server/workspace/`: your files, mounted at `/config/workspace`. Set
  `CODE_SERVER_WORKSPACE` to use another folder.

## Ports

code-server opens no port on the host. Traefik sends the traffic to port
`8443` of the container. This port uses HTTP, not HTTPS.
