# Mealie

https://mealie.io/

Mealie is a self-hosted recipe manager and meal planner. You can import a
recipe from a URL, plan meals for the week, and make shopping lists. Traefik
serves it at `mealie.${SITE}`.

Mealie keeps its data in an SQLite database in `mealie/data/`.

## Set up the service

1. Start the service:

   ```bash
   docker-compose up -d mealie
   ```

2. Open `https://mealie.${SITE}` and log in with the default administrator:

   - Email: `changeme@example.com`
   - Password: `MyPassword`

3. Change the email and the password of this account at once. Anyone who
   reaches the site can use the default account until you change it.

4. Create the accounts for the other users in the administrator settings, or
   send them an invitation link.

## Variables

| Variable               | Default        | Description                                           |
| ---------------------- | -------------- | ----------------------------------------------------- |
| `MEALIE_ALLOW_SIGNUP`  | `false`        | If `true`, anyone can create an account.              |
| `MEALIE_GPID`          | `1000`         | The group ID that owns the files in `data/`.          |
| `MEALIE_IMAGE_VERSION` | `latest`       | The tag of the `ghcr.io/mealie-recipes/mealie` image. |
| `MEALIE_PUID`          | `1000`         | The user ID that owns the files in `data/`.           |
| `SITE`                 | `localhost`    | The domain. Mealie uses `mealie.${SITE}`.             |
| `TZ`                   | `Europe/Paris` | The time zone.                                        |

Mealie has its own login, so Traefik does not add basic authentication.

## Ports

Mealie listens on TCP port `9000` inside the container. Traefik sends the
traffic to this port. The service does not open a port on the host.

Further information is in the
[Mealie documentation](https://docs.mealie.io/documentation/getting-started/installation/installation-checklist/).
