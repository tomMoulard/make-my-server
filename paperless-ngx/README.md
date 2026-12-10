# Paperless-ngx

https://docs.paperless-ngx.com/

Paperless-ngx is a document management system. It scans your documents with
OCR (optical character recognition, which turns an image into text), indexes
them, and makes them searchable. This stack runs three containers:

- `paperless-ngx`: the web application, served at `paperless.${SITE}` through
  Traefik.
- `paperless-ngx-db`: the PostgreSQL database.
- `paperless-ngx-redis`: the Redis broker that holds the background tasks.

Only the web application is on the `srv` network. The database and Redis are
on the internal `paperless-ngx-internal` network.

## Set up the service

1. Set a secret key in `.env`. Paperless-ngx uses it to sign sessions:

   ```bash
   PAPERLESS_NGX_SECRET_KEY=$(openssl rand -hex 32)
   ```

2. Set a strong database password in `.env`:

   ```bash
   PAPERLESS_NGX_POSTGRES_PASSWORD=$(openssl rand -hex 16)
   ```

3. Set `PAPERLESS_NGX_ADMIN_USER` and `PAPERLESS_NGX_ADMIN_PASSWORD` in `.env`.
   Paperless-ngx creates this administrator on the first start.

4. Start the service:

   ```bash
   docker-compose up -d paperless-ngx
   ```

   The first start applies the database migrations. It can take a few minutes.

5. Open `https://paperless.${SITE}` and log in with the administrator account.

If you do not set the administrator variables, create the user by hand:

```bash
docker-compose exec paperless-ngx createsuperuser
```

Paperless-ngx has its own login, so Traefik does not add basic auth in front of
it. The mobile applications and the API cannot send basic auth.

## Variables

| Variable | Default | Description |
| --- | --- | --- |
| `PAPERLESS_NGX_ADMIN_PASSWORD` | empty | Password of the first administrator. |
| `PAPERLESS_NGX_ADMIN_USER` | empty | Name of the first administrator. If empty, no user is created. |
| `PAPERLESS_NGX_GPID` | `1000` | Group ID that owns the files in the bind mounts. |
| `PAPERLESS_NGX_IMAGE_VERSION` | `latest` | Tag of the Paperless-ngx image. |
| `PAPERLESS_NGX_OCR_LANGUAGE` | `eng` | Tesseract languages for OCR, for example `deu+eng`. |
| `PAPERLESS_NGX_POSTGRES_DATABASE` | `paperless` | Name of the database. |
| `PAPERLESS_NGX_POSTGRES_IMAGE_VERSION` | `17` | Tag of the PostgreSQL image. |
| `PAPERLESS_NGX_POSTGRES_PASSWORD` | `paperless` | Password of the database user. |
| `PAPERLESS_NGX_POSTGRES_USER` | `paperless` | Name of the database user. |
| `PAPERLESS_NGX_PUID` | `1000` | User ID that owns the files in the bind mounts. |
| `PAPERLESS_NGX_REDIS_IMAGE_VERSION` | `8` | Tag of the Redis image. |
| `PAPERLESS_NGX_SECRET_KEY` | `CHANGE_ME` | Secret key that signs the sessions. Change it. |

The stack also reads `SITE` and `TZ`.

The PostgreSQL tag holds only the major version. A new major version of
PostgreSQL cannot read the old data folder. To upgrade, dump the database,
change the tag, then restore the dump.

## Folders

The containers keep their data in these folders under `paperless-ngx/`:

- `consume/`: put a file here, and Paperless-ngx imports it.
- `data/`: the search index and the application data.
- `db/`: the PostgreSQL data.
- `export/`: the output of the `document_exporter` command.
- `media/`: the original documents and the archived PDF files.
- `redis/`: the Redis data.

## Ports

The stack opens no port on the host. Traefik reaches the web application on
port `8000` of the `srv` network.
