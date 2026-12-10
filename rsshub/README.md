# RSSHub

https://docs.rsshub.app/

RSSHub makes RSS feeds for websites that do not publish one. This stack runs
two containers:

- `rsshub`: the feed server, served at `rsshub.${SITE}` through Traefik.
- `rsshub-redis`: a Redis cache. RSSHub keeps fetched pages in it, so it sends
  fewer requests to the source websites.

## Set up the service

1. Set `USERS` in `.env` for the Traefik basic auth. RSSHub has no login of its
   own, so Traefik asks for a user name and a password.

2. Start the service:

   ```bash
   docker-compose up -d rsshub
   ```

3. Open `https://rsshub.${SITE}/` to see the welcome page. Add a feed to your
   reader with the user name and password in the URL, for example
   `https://<user>:<password>@rsshub.${SITE}/github/issue/DIYgod/RSSHub`.

The list of routes is in the [RSSHub documentation](https://docs.rsshub.app/routes/).

## Variables

| Variable                     | Default        | Description                                       |
| ---------------------------- | -------------- | ------------------------------------------------- |
| `RSSHUB_CACHE_EXPIRE`        | `300`          | The time in seconds to keep a route in the cache. |
| `RSSHUB_IMAGE_VERSION`       | `latest`       | The tag of the `diygod/rsshub` image.             |
| `RSSHUB_REDIS_IMAGE_VERSION` | `alpine`       | The tag of the `redis` image.                     |
| `TZ`                         | `Europe/Paris` | The time zone of the feed dates.                  |

## Ports

The stack opens no host port. Traefik sends the traffic to port `1200` of the
`rsshub` container. Redis listens on port `6379` on the `srv` network only.

## Data

Redis writes its cache to `rsshub/redis/`. You can delete this directory at any
time. RSSHub fills the cache again.
