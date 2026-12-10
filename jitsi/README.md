# Jitsi Meet

https://jitsi.org/jitsi-meet/

Jitsi Meet is an open source video conference server. This stack runs the
four containers from [docker-jitsi-meet](https://github.com/jitsi/docker-jitsi-meet):

- `jitsi-web`: the web application, served at `meet.${SITE}` through Traefik.
- `jitsi-prosody`: the XMPP server (the chat protocol that carries signaling).
- `jitsi-jicofo`: the conference focus, which assigns participants to a bridge.
- `jitsi-jvb`: the video bridge, which relays audio and video.

## Set up the service

1. Set strong passwords in `.env`. The internal components use them to log in
   to the XMPP server:

   ```bash
   JITSI_JICOFO_AUTH_PASSWORD=$(openssl rand -hex 16)
   JITSI_JVB_AUTH_PASSWORD=$(openssl rand -hex 16)
   ```

2. Open UDP port `10000` (`JITSI_JVB_PORT`) in the firewall. Audio and video go
   straight to the bridge on this port. They do not go through Traefik.

3. If the server is behind NAT, set `JITSI_JVB_ADVERTISE_IPS` to its public IP
   address. Otherwise, the bridge finds the address with STUN.

4. Start the service:

   ```bash
   docker-compose up -d jitsi-web jitsi-prosody jitsi-jicofo jitsi-jvb
   ```

5. Create a user that can open rooms:

   ```bash
   docker-compose exec jitsi-prosody prosodyctl --config /config/prosody.cfg.lua \
     register <user> meet.jitsi <password>
   ```

## Authentication

By default, only registered users can create a room (`JITSI_ENABLE_AUTH=1`).
Guests can join a room after a registered user opens it
(`JITSI_ENABLE_GUESTS=1`). To let anyone create a room, set
`JITSI_ENABLE_AUTH=0`.

Do not put Traefik basic auth in front of Jitsi. The mobile applications cannot
send it.

## Configuration

The containers write their generated configuration to `jitsi/<container>/` on
the first start. If you change a variable in `.env` after the first start,
delete these directories, then restart the stack.

Docker Desktop for macOS does not let prosody change the owner of these
directories. Prosody then cannot write its certificates, and jicofo and the
bridge cannot log in. On a Linux server, the bind mounts work.

Further information is in the
[Jitsi handbook](https://jitsi.github.io/handbook/docs/devops-guide/devops-guide-docker).
