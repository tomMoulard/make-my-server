# Actual

https://actualbudget.org

Actual is a local-first personal finance application. It uses envelope
budgeting. This service runs the Actual sync server, which also serves the web
application. Traefik serves it at `actual.${SITE}`.

## Set up the service

1. Start the service:

   ```bash
   docker-compose up -d actual
   ```

2. Open `https://actual.${SITE}` in a browser.

3. Set the server password on the first visit. Do this right after the first
   start, because the first visitor sets the password.

4. Create a budget, or import a budget from a file.

The web application needs HTTPS in the browser. Traefik gives it HTTPS.

## Variables

| Variable                                | Default    | Description                                        |
| --------------------------------------- | ---------- | -------------------------------------------------- |
| `ACTUAL_IMAGE_VERSION`                  | `latest`   | The tag of the `actualbudget/actual-server` image. |
| `ACTUAL_LOGIN_METHOD`                   | `password` | The login method: `password`, `header` or `openid`. |
| `ACTUAL_UPLOAD_FILE_SIZE_LIMIT_MB`      | `20`       | The largest budget file that you can upload, in MB. |
| `ACTUAL_UPLOAD_FILE_SYNC_SIZE_LIMIT_MB` | `20`       | The largest sync file that you can upload, in MB.  |

## Ports

The container listens on port `5006`. The service publishes no port on the
host. Traefik sends the traffic to the container on the `srv` network.

## Data

The server keeps the budget files and the account data in `actual/data/`. Back
up this directory.

Further information is in the
[Actual documentation](https://actualbudget.org/docs/install/docker).
