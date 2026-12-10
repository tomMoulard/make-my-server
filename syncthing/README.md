# Syncthing

https://syncthing.net/

Syncthing is an open source file synchronization program. It keeps folders in
sync between your devices. The devices connect to each other directly. No
central server keeps a copy of your files.

Traefik serves the web interface at `syncthing.${SITE}`.

## Set up the service

1. Set `SYNCTHING_PUID` and `SYNCTHING_GPID` in `.env` to the user and group
   that must own the synchronized files. The default is `1000`.

2. Open these ports in the firewall:

   - TCP and UDP `22000` (`SYNCTHING_PORT`): the devices sync files on this port.
   - UDP `21027` (`SYNCTHING_DISCOVERY_PORT`): devices on the local network find
     each other on this port.

3. Start the service:

   ```bash
   docker-compose up -d syncthing
   ```

4. Open `https://syncthing.${SITE}` and log in with the Traefik basic auth
   user.

5. In Actions > Settings > GUI, set a user and a password. Until you do this,
   the web interface has no login of its own.

6. Add the ID of your other devices, then share folders with them.

## Storage

The container keeps all its state in `syncthing/data/`, mounted at
`/var/syncthing`. This folder holds the configuration, the keys, the database
and the default `Sync` folder. Create every shared folder under
`/var/syncthing`. A folder outside this path is lost when the container
restarts.

## Variables

| Variable                   | Default | Description                             |
| -------------------------- | ------- | --------------------------------------- |
| `SYNCTHING_DISCOVERY_PORT` | `21027` | Host UDP port for local discovery.      |
| `SYNCTHING_GPID`           | `1000`  | Group ID that owns the files.           |
| `SYNCTHING_IMAGE_VERSION`  | `2.2.0` | Tag of the `syncthing/syncthing` image. |
| `SYNCTHING_PORT`           | `22000` | Host TCP and UDP port for syncing.      |
| `SYNCTHING_PUID`           | `1000`  | User ID that owns the files.            |

If you change `SYNCTHING_PORT`, the container still listens on `22000`. Add
`tcp://<your host>:<port>` to the listen addresses of the device in Syncthing,
so the other devices use the new port.

## Ports

| Port    | Protocol | Use                                   |
| ------- | -------- | ------------------------------------- |
| `8384`  | TCP      | Web interface. Only Traefik uses it.  |
| `22000` | TCP, UDP | File synchronization.                 |
| `21027` | UDP      | Local discovery.                      |

Further information is in the [Syncthing documentation](https://docs.syncthing.net/).
