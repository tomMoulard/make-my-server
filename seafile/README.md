# Seafile

https://www.seafile.com/en/home/

Seafile stores your files and syncs them between your computers and phones.
This stack runs three containers:

- `seafile`: the Seafile server and its web interface, served at
  `seafile.${SITE}` through Traefik.
- `seafile-db`: the MariaDB database. It is on the `seafile-internal` network
  only.
- `seafile-memcached`: the memcached cache. It is on the `seafile-internal`
  network only.

Traefik does not expose the database or the cache. Seafile has its own login.
For this reason, it does not use the `basic_auth` middleware.

## Set up the service

1. Set `SEAFILE_JWT_PRIVATE_KEY` and `SEAFILE_ADMIN_PASSWORD` in `.env`. The
   key must have 32 characters or more. You can make one with this command:

   ```bash
   openssl rand -hex 24
   ```

2. Start the service:

   ```bash
   docker-compose up -d seafile
   ```

   Docker Compose also starts `seafile-db` and `seafile-memcached`.

3. Open `https://seafile.${SITE}` and log in with `SEAFILE_ADMIN_EMAIL` and
   `SEAFILE_ADMIN_PASSWORD`.

If `SEAFILE_JWT_PRIVATE_KEY` is empty, Seafile does not start and its
healthcheck fails. Keep the same key after the first start.

Seafile reads `SEAFILE_ADMIN_EMAIL` and `SEAFILE_ADMIN_PASSWORD` on the first
start only. If `SEAFILE_ADMIN_PASSWORD` is empty, Seafile does not create the
administrator. To create one later, run this command:

```bash
docker-compose exec seafile /opt/seafile/seafile-server-latest/reset-admin.sh
```

## Variables

| Variable                          | Default                 | Description                                              |
|-----------------------------------|-------------------------|----------------------------------------------------------|
| `SEAFILE_ADMIN_EMAIL`             | `admin@localhost.local` | The email of the administrator. First start only.        |
| `SEAFILE_ADMIN_PASSWORD`          | (empty)                 | The password of the administrator. First start only.     |
| `SEAFILE_IMAGE_VERSION`           | `13.0-latest`           | The tag of the `seafileltd/seafile-mc` image.            |
| `SEAFILE_JWT_PRIVATE_KEY`         | (empty)                 | The key that signs the tokens of Seafile. Required.      |
| `SEAFILE_MARIADB_IMAGE_VERSION`   | `10.11`                 | The tag of the `mariadb` image.                          |
| `SEAFILE_MEMCACHED_IMAGE_VERSION` | `1.6.29`                | The tag of the `memcached` image.                        |
| `SEAFILE_MYSQL_PASSWORD`          | `seafile`               | The password of the database user of Seafile.            |
| `SEAFILE_MYSQL_ROOT_PASSWORD`     | `pass`                  | The password of the database root user.                  |
| `SEAFILE_MYSQL_USER`              | `seafile`               | The database user of Seafile.                            |

Seafile creates three databases on the first start: `ccnet_db`, `seafile_db`
and `seahub_db`.

## Ports

This stack opens no port on the host. Traefik sends the web traffic to Seafile
on port `80`. The desktop and mobile clients use the same address,
`https://seafile.${SITE}`.

## Data

The files and the configuration of Seafile go in `seafile/data/`. The database
goes in `seafile/db/`. Git ignores both folders.

## Not included

The upstream stack can also run SeaDoc, the notification server and Seafile
AI. This stack turns off SeaDoc and the notification server, because their
containers are not part of it.

## Memory

Memcached uses 256 MB of RAM at most.

Further information is in the
[Seafile documentation](https://manual.seafile.com/latest/).
