# Frigate

https://frigate.video/

Frigate is a network video recorder (NVR) for IP cameras. It records the
camera streams and detects people, cars and other objects in real time. It
uses the CPU for detection by default. A Coral or a GPU makes detection much
faster.

Traefik serves the Frigate web interface at `frigate.${SITE}`. The web
interface asks for a login. Frigate makes this login on its own, so there is no
Traefik basic auth in front of it.

## Set up the service

1. Start the service:

   ```bash
   docker-compose up -d frigate
   ```

2. Read the password of the `admin` user in the logs. Frigate prints it once,
   on the first start:

   ```bash
   docker-compose logs frigate | grep -A1 'User: admin'
   ```

3. Open `https://frigate.${SITE}`, log in, and change the password.

4. Add your cameras with the camera wizard in the web interface, or edit
   `frigate/config/config.yml`. Frigate creates this file on the first start.

5. If your cameras need a password, put it in `FRIGATE_RTSP_PASSWORD`. Then
   write `{FRIGATE_RTSP_PASSWORD}` in the camera URL in `config.yml`. The
   password then stays out of the configuration file.

6. To use a Coral or a GPU, add it to `devices` in
   `docker-compose.frigate.yml`. The comments in that file show examples.

## Variables

| Variable | Default | Description |
| --- | --- | --- |
| `FRIGATE_IMAGE_VERSION` | `stable` | The tag of the Frigate image. |
| `FRIGATE_RTSP_PASSWORD` | (empty) | The camera password that `config.yml` can use. |
| `FRIGATE_SHM_SIZE` | `512mb` | The shared memory for the frames. Add about 64 MB for each extra camera. |
| `FRIGATE_WEBRTC_PORT` | `8555` | The host port for the WebRTC live view (TCP and UDP). |

## Ports

| Port | Open to | Use |
| --- | --- | --- |
| `8971` | Traefik only | The web interface and the API. They ask for a login. |
| `5000` | The container only | The internal API. It has no login, so it is never published. |
| `8554` | The container only | The RTSP restream. It has no login, so it is not published. |
| `8555` TCP and UDP | The internet | The WebRTC live view. |

The browser gets the WebRTC video straight from port `8555`. Open it in the
firewall if you want WebRTC. If you do not open it, the live view uses a slower
stream through Traefik. If the server is behind NAT, add its public IP address
to `go2rtc.webrtc.candidates` in `config.yml`. If you change
`FRIGATE_WEBRTC_PORT`, use the new port in these candidates too.

## Data

- `frigate/config/` holds `config.yml`, the database and the model cache.
- `frigate/media/` holds the recordings, the snapshots and the clips. It can
  get large. Set the retention in `config.yml`.

Frigate serves port `8971` over TLS with a self-signed certificate. Traefik
accepts this certificate through the `frigate` transport in
`traefik/dynamic_conf/frigate.yml`.

Further information is in the
[Frigate documentation](https://docs.frigate.video/).
