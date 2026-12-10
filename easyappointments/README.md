# Easy!Appointments

https://easyappointments.org/

Easy!Appointments is an open source appointment scheduler. Your customers book
an appointment on a web page. You manage the services, the providers and the
working plans from an admin panel.

This stack runs two containers:

- `easyappointments`: the web application, served at
  `easyappointments.${SITE}` through Traefik.
- `easyappointments-db`: the MariaDB database. Only the application can reach
  it, on the `easyappointments-internal` network.

## Set up the service

1. Set strong database passwords in `.env`:

   ```bash
   EASYAPPOINTMENTS_MYSQL_PASSWORD=$(openssl rand -hex 16)
   EASYAPPOINTMENTS_MYSQL_ROOT_PASSWORD=$(openssl rand -hex 16)
   ```

2. Start the service:

   ```bash
   docker-compose up -d easyappointments
   ```

3. Open `https://easyappointments.${SITE}`. The application sends you to the
   installation page.

4. Fill in the administrator account and the company details, then click
   Install. Do this step immediately after the first start. Until you do it,
   anyone who opens the page can create the administrator account.

The application has its own login, so Traefik does not add basic auth.

## Variables

| Variable | Default | Description |
| --- | --- | --- |
| `EASYAPPOINTMENTS_IMAGE_VERSION` | `1.5.2` | Tag of the `alextselegidis/easyappointments` image. |
| `EASYAPPOINTMENTS_MARIADB_IMAGE_VERSION` | `11.4` | Tag of the `mariadb` image. |
| `EASYAPPOINTMENTS_LANGUAGE` | `english` | Default language of the interface. |
| `EASYAPPOINTMENTS_MYSQL_DATABASE` | `easyappointments` | Name of the database. |
| `EASYAPPOINTMENTS_MYSQL_USER` | `easyappointments` | Database user of the application. |
| `EASYAPPOINTMENTS_MYSQL_PASSWORD` | `easyappointments` | Password of the database user. |
| `EASYAPPOINTMENTS_MYSQL_ROOT_PASSWORD` | `pass` | Password of the MariaDB root user. |
| `EASYAPPOINTMENTS_MAIL_PROTOCOL` | `mail` | `mail` uses the PHP mail function. `smtp` uses the server below. |
| `EASYAPPOINTMENTS_MAIL_SMTP_HOST` | empty | SMTP server. |
| `EASYAPPOINTMENTS_MAIL_SMTP_PORT` | `587` | SMTP port. |
| `EASYAPPOINTMENTS_MAIL_SMTP_CRYPTO` | `tls` | `tls` or `ssl`. |
| `EASYAPPOINTMENTS_MAIL_SMTP_AUTH` | `0` | If the SMTP server needs a login, set `1`. |
| `EASYAPPOINTMENTS_MAIL_SMTP_USER` | empty | SMTP user. |
| `EASYAPPOINTMENTS_MAIL_SMTP_PASS` | empty | SMTP password. |
| `EASYAPPOINTMENTS_MAIL_FROM_ADDRESS` | empty | Sender address of the notification emails. |
| `EASYAPPOINTMENTS_MAIL_FROM_NAME` | `Easy!Appointments` | Sender name of the notification emails. |

The image has no `sendmail` program, so the `mail` protocol sends nothing. To
send appointment notifications, set `EASYAPPOINTMENTS_MAIL_PROTOCOL=smtp` and
fill in the SMTP variables.

Do not change the database passwords after the first start. When MariaDB
creates the database in `easyappointments/db/`, it reads the passwords. It does
not read them again.

## Ports

The stack opens no port on the host. Traefik reaches the application on port
`80` inside the `srv` network.

## Data

All the data is in the database, in `easyappointments/db/`. Back up this
directory. The application container keeps only caches, logs and sessions. A
restart logs out the users.
