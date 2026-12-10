# Metabase

https://www.metabase.com/

Metabase is an open source business intelligence tool. You connect it to your
databases, then you ask questions and build dashboards from a web interface.
This stack runs two containers:

- `metabase`: the web application, served at `metabase.${SITE}` through Traefik.
- `metabase-db`: a Postgres database that stores the Metabase application data
  (users, questions, dashboards). It is not reachable from the internet.

## Set up the service

1. Set a strong database password and an encryption key in `.env`. Metabase
   uses the key to encrypt the connection details of the databases you add:

   ```bash
   METABASE_POSTGRES_PASSWORD=$(openssl rand -hex 16)
   METABASE_ENCRYPTION_SECRET_KEY=$(openssl rand -hex 32)
   ```

2. Start the service:

   ```bash
   docker-compose up -d metabase
   ```

3. Open `https://metabase.${SITE}`, then create the admin account. Do this
   immediately after the first start. Until you create the account, anyone who
   opens the page can create it.

The first start runs the database migrations. It can take a few minutes before
the page loads.

Do not change or lose the encryption key after you set it. Without it, Metabase
cannot read the stored connection details.

## Variables

| Variable                          | Default     | Description                                   |
|-----------------------------------|-------------|-----------------------------------------------|
| `METABASE_IMAGE_VERSION`          | `v0.65.x`   | The `metabase/metabase` image tag.            |
| `METABASE_ENCRYPTION_SECRET_KEY`  | empty       | The key that encrypts the connection details. It must have 16 characters or more. If it is empty, Metabase does not encrypt them. |
| `METABASE_POSTGRES_DATABASE`      | `metabase`  | The name of the application database.         |
| `METABASE_POSTGRES_IMAGE_VERSION` | `16-alpine` | The `postgres` image tag.                     |
| `METABASE_POSTGRES_PASSWORD`      | `metabase`  | The password of the application database.     |
| `METABASE_POSTGRES_USER`          | `metabase`  | The user of the application database.         |

Metabase also uses `SITE` for its public URL and `TZ` for its time zone.

## Ports

The stack does not open a port on the host. Traefik sends the traffic to port
`3000` of the `metabase` container. Postgres listens on port `5432` on the
internal `metabase-internal` network only.

## Data

Postgres stores its data in `metabase/db/`. Back up this directory, or run
`pg_dump` in the `metabase-db` container.

Further information is in the
[Metabase documentation](https://www.metabase.com/docs/latest/installation-and-operation/running-metabase-on-docker).
