# Radicale

https://radicale.org/

Radicale is a CalDAV and CardDAV server. It keeps your calendars, tasks and
contacts, and your phone and desktop clients sync with it. The service is
served at `radicale.${SITE}` through Traefik.

The image is
[`tomsquest/docker-radicale`](https://github.com/tomsquest/docker-radicale).
It follows the Radicale releases and runs Radicale as a user that is not root.

Radicale checks the passwords itself, from the htpasswd file `conf/users`. For
this reason, it does not use the `basic_auth` middleware. Each user can read
and write only the collections of that user.

## Set up the service

1. Create the users file with one user. You must do this step first, because
   Radicale does not start without the file:

   ```bash
   htpasswd -cB radicale/conf/users alice
   ```

   If `htpasswd` is not on the host, use the `httpd` image:

   ```bash
   docker run --rm httpd:2-alpine htpasswd -nB alice >> radicale/conf/users
   ```

2. To add more users, run the same command without `-c`:

   ```bash
   htpasswd -B radicale/conf/users bob
   ```

3. Start the service:

   ```bash
   docker-compose up -d radicale
   ```

4. Open `https://radicale.${SITE}`, log in, and create a calendar or an
   address book.

5. In your client, add a CalDAV or CardDAV account with the URL
   `https://radicale.${SITE}/`, your user name and your password.

Radicale reads `conf/users` at each login, so you do not restart it after you
change a user.

## Configuration

The Radicale configuration is in `conf/config`. The container mounts the
`conf/` folder read-only on `/config`. Git ignores `conf/users`.

## Variables

| Variable                 | Default  | Description                                    |
|--------------------------|----------|------------------------------------------------|
| `RADICALE_IMAGE_VERSION` | `latest` | The tag of the `tomsquest/docker-radicale` image. |

## Ports

This service opens no port on the host. Traefik sends the traffic to Radicale
on port `5232`.

## Data

The calendars and the address books go in `radicale/data/`. Git ignores this
folder. To make a backup, copy this folder.

Further information is in the
[Radicale documentation](https://radicale.org/v3.html).
