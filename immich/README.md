# Immich

https://immich.app/

Immich is a self-hosted photo and video backup server. It has web, Android and
iOS applications. This stack runs four containers:

- `immich`: the server and the web application, served at `immich.${SITE}`
  through Traefik.
- `immich-machine-learning`: face detection and smart search.
- `immich-redis`: a Valkey queue for the background jobs.
- `immich-db`: the Immich Postgres image, with the vector extensions that
  Immich needs.

## Set up the service

1. Set a strong database password in `.env`. Use only letters and digits:

   ```bash
   IMMICH_POSTGRES_PASSWORD=$(openssl rand -hex 16)
   ```

2. Start the service:

   ```bash
   docker-compose up -d immich immich-machine-learning
   ```

3. Open `https://immich.${SITE}` and create the first user. This user becomes
   the administrator.

Immich has its own login, so Traefik does not add basic auth. The mobile
applications cannot send basic auth.

## Variables

| Variable                        | Default                              | Description                         |
| ------------------------------- | ------------------------------------ | ----------------------------------- |
| `IMMICH_IMAGE_VERSION`          | `v3`                                 | Tag of the server and ML images.    |
| `IMMICH_POSTGRES_DATABASE`      | `immich`                             | Name of the database.               |
| `IMMICH_POSTGRES_IMAGE_VERSION` | `14-vectorchord0.4.3-pgvectors0.2.0` | Tag of the Immich Postgres image.   |
| `IMMICH_POSTGRES_PASSWORD`      | `immich`                             | Password of the database user.      |
| `IMMICH_POSTGRES_USER`          | `immich`                             | Name of the database user.          |
| `IMMICH_VALKEY_IMAGE_VERSION`   | `9`                                  | Tag of the Valkey image.            |
| `TZ`                            | `Europe/Paris`                       | Time zone of the containers.        |

Use the same major version for the server and the machine learning images.
Before you change `IMMICH_IMAGE_VERSION`, read the
[release notes](https://github.com/immich-app/immich/releases).

## Data

- `immich/library/`: the uploaded photos and videos.
- `immich/postgres/`: the database. Do not put it on a network share.
- `immich/model-cache/`: the downloaded machine learning models.

Back up `immich/library/` and the database. Immich also writes a daily database
dump to `immich/library/backups/`.

## Ports

Immich opens no port on the host. Traefik sends the traffic to port `2283` of
the `immich` container. The other containers are only on the internal
`immich-internal` network.

## Hardware acceleration

This stack runs the machine learning and the video transcoding on the CPU. To
use a GPU, read the
[machine learning](https://docs.immich.app/features/ml-hardware-acceleration)
and [transcoding](https://docs.immich.app/features/hardware-transcoding)
guides.
