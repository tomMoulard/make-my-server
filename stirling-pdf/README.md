# Stirling-PDF

https://github.com/Stirling-Tools/Stirling-PDF

Stirling-PDF is a web application that edits PDF files on your own server.
It can merge, split, compress, convert and sign files, and it can read text
with OCR (optical character recognition). Traefik serves it at
`pdf.${SITE}`.

## Set up the service

1. Set the first administrator account in `.env`:

   ```bash
   STIRLING_PDF_ADMIN_USERNAME=admin
   STIRLING_PDF_ADMIN_PASSWORD=$(openssl rand -hex 16)
   ```

2. Start the service:

   ```bash
   docker-compose up -d stirling-pdf
   ```

3. Open `https://pdf.${SITE}` and log in with the account from step 1.

The application creates the administrator account on the first start only.
If you change the password variable later, the application ignores it.
Change the password in the web interface instead.

## Authentication

The login of Stirling-PDF is always on. Anonymous users cannot use the web
interface or the API. To call the API from a script, create an API key in the
account settings of the web interface. Then send it in the `X-API-KEY` header.

## Variables

| Variable                      | Default     | Description                                    |
| ----------------------------- | ----------- | ---------------------------------------------- |
| `STIRLING_PDF_ADMIN_PASSWORD` | `CHANGE_ME` | The password of the first administrator.       |
| `STIRLING_PDF_ADMIN_USERNAME` | `admin`     | The username of the first administrator.       |
| `STIRLING_PDF_IMAGE_VERSION`  | `latest`    | The tag of the `stirlingtools/stirling-pdf` image. |
| `STIRLING_PDF_PGID`           | `1000`      | The group ID that owns the data folders.       |
| `STIRLING_PDF_PUID`           | `1000`      | The user ID that owns the data folders.        |

## Ports

The container listens on port `8080` on the `srv` network. Traefik sends the
traffic to this port. The service opens no port on the host.

## Data

The service keeps its data in these folders:

- `configs/`: the settings, the user database and the encryption key.
- `customFiles/`: your own static files and templates.
- `logs/`: the application logs.
- `pipeline/`: the folders for automatic processing.
- `storage/`: the files that users keep on the server.

Back up `configs/credential-encryption.key`. Without it, the application
cannot read its stored secrets.
