# Discourse

https://www.discourse.org/

Discourse is an open source discussion forum. This stack runs three
containers:

- `discourse`: the web application, served at `discourse.${SITE}` through
  Traefik. It uses the official
  [discourse/discourse](https://hub.docker.com/r/discourse/discourse) image.
- `discourse-postgres`: the PostgreSQL database, with the pgvector extension
  that the bundled AI plugin needs.
- `discourse-redis`: the Redis cache and job queue.

Discourse marks the `discourse/discourse` image as experimental. The upstream
team supports only the standard install with the `launcher` script.

## Set up the service

1. Set a strong database password in `.env`:

   ```bash
   DISCOURSE_POSTGRES_PASSWORD=$(openssl rand -hex 16)
   ```

2. Set `DISCOURSE_DEVELOPER_EMAILS` to your email address. The account that
   signs up with this address becomes an administrator.

3. Set the SMTP variables. Discourse sends an email to confirm each new
   account, so it does not work without a mail server.

4. Start the service:

   ```bash
   docker-compose up -d discourse
   ```

   The first start runs the database migrations and compiles the assets. It
   takes several minutes. The healthcheck waits up to 10 minutes.

5. Open `https://discourse.${SITE}` and sign up with the administrator email.

If you have no mail server yet, you can create an administrator from the
command line:

```bash
docker-compose exec -w /var/www/discourse discourse \
  su discourse -c 'bundle exec rake admin:create'
```

## Variables

| Variable                           | Default           | Description                                     |
|------------------------------------|-------------------|-------------------------------------------------|
| `DISCOURSE_DEVELOPER_EMAILS`       | `admin@localhost` | Comma separated emails of the administrators.   |
| `DISCOURSE_IMAGE_VERSION`          | `2026.7.7`        | Tag of the `discourse/discourse` image.         |
| `DISCOURSE_POSTGRES_IMAGE_VERSION` | `pg18`            | Tag of the `pgvector/pgvector` image.           |
| `DISCOURSE_POSTGRES_PASSWORD`      | `CHANGE_ME`       | Password of the `discourse` database user.      |
| `DISCOURSE_REDIS_IMAGE_VERSION`    | `7.4-alpine`      | Tag of the `redis` image.                       |
| `DISCOURSE_SMTP_ADDRESS`           | empty             | Host name of the SMTP server.                   |
| `DISCOURSE_SMTP_PASSWORD`          | empty             | Password for the SMTP server.                   |
| `DISCOURSE_SMTP_PORT`              | `587`             | Port of the SMTP server.                        |
| `DISCOURSE_SMTP_USER_NAME`         | empty             | User name for the SMTP server.                  |

The forum uses the host name `discourse.${SITE}`. Discourse writes this name in
links and emails, so set `SITE` before the first start.

## Ports

The stack opens no port on the host. Traefik sends the HTTP traffic to port
`80` of the `discourse` container. PostgreSQL and Redis are only on the
`discourse-internal` network.

## Data

The containers keep their data in these directories:

- `discourse/shared`: uploads, backups and logs.
- `discourse/postgres`: the database.
- `discourse/redis`: the Redis snapshots.

Discourse makes a backup every week in `discourse/shared/backups`.
