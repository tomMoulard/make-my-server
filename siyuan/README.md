# SiYuan

https://b3log.org/siyuan/en/

SiYuan is a note-taking application that stores notes as blocks. You can link
and reference each block. This service runs the SiYuan server and serves it at
`siyuan.${SITE}` through Traefik.

## Set up the service

1. Set a strong access code in `.env`. SiYuan asks for this code before it
   opens the notes, and its API refuses requests without it:

   ```bash
   SIYUAN_ACCESS_AUTH_CODE=$(openssl rand -hex 16)
   ```

2. Set `SIYUAN_PUID` and `SIYUAN_GPID` to the user and group that must own the
   files in `siyuan/workspace/`.

3. Start the service:

   ```bash
   docker-compose up -d siyuan
   ```

4. Open `https://siyuan.${SITE}` and enter the access code.

## Variables

| Variable                  | Default     | Description                               |
| ------------------------- | ----------- | ----------------------------------------- |
| `SIYUAN_ACCESS_AUTH_CODE` | `CHANGE_ME` | The code that unlocks the web interface.  |
| `SIYUAN_GPID`             | `1000`      | The group that owns the workspace files.  |
| `SIYUAN_IMAGE_VERSION`    | `v3.9.0`    | The tag of the `b3log/siyuan` image.      |
| `SIYUAN_PUID`             | `1000`      | The user that owns the workspace files.   |

## Ports

SiYuan listens on port `6806` inside the container. The service does not open a
port on the host. Traefik is the only entry point.

## Data

SiYuan keeps the notes, the assets and the configuration in
`siyuan/workspace/`. Back up this directory to keep your notes.

Further information is in the
[SiYuan repository](https://github.com/siyuan-note/siyuan).
