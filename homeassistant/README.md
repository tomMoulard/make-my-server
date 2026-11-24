# Home Assistant

https://www.home-assistant.io

Open source home automation that puts local control and privacy first. Powered
by a worldwide community of tinkerers and DIY enthusiasts. Perfect to run on a
Raspberry Pi or a local server.

Note that traefik's basic auth cannot be used with home assistant, as
[HA does not support](https://github.com/home-assistant/iOS/issues/193#issuecomment-760662881)
using the `Authorization` header for anything else than HA.


## configuration

HA reads `configuration.yaml` from this directory. The container mounts it
read-only at `/config/configuration.yaml`, so you edit it here, not in
`config/`. After a change, restart HA: `docker compose restart homeassistant`.

To enable [prometheus metrics](https://www.home-assistant.io/integrations/prometheus/),
add the following to `configuration.yaml`:

```yaml
prometheus:
```

You can also [configure basic informations](https://www.home-assistant.io/docs/configuration/basic/)
about your home assistant instance by setting the `homeassistant` key in
`configuration.yaml`. It is the recommended way to configure your instance as
is is not possible to secure the instance with traefik's basic auth.

Here is how to tell HA that it is [behind](https://www.home-assistant.io/integrations/http/#reverse-proxies)
a reverse proxy:

```yaml
http:
  use_x_forwarded_for: true
  trusted_proxies:
    - 127.0.0.1   # localhost
    - ::1         # localhost but in IPv6
    - 172.0.0.0/8 # docker network
```

Recent versions of HA (2026.11 at the time of writing) keep the `http`
configuration in `config/.storage/http`. HA reads the `http` YAML block only
once, at the first start, and ignores it after that. If HA answers `400` through
traefik and logs `A request from a reverse proxy was received from ...`, do
these steps:

1. Stop HA: `docker compose stop homeassistant`.
2. In `config/.storage/http`, add `"use_x_forwarded_for": true` and
   `"trusted_proxies": ["127.0.0.1/32", "::1/128", "172.18.0.0/16"]` to the
   `stable` object. Use the subnet of your `srv` network.
3. Start HA: `docker compose start homeassistant`.

## Zigbee

To give HA a Zigbee USB coordinator (for example a SONOFF ZBDongle-E), set
`HOME_ASSISTANT_ZIGBEE_DEVICE` in `.env` to the stable path of the device:

```bash
HOME_ASSISTANT_ZIGBEE_DEVICE=/dev/serial/by-id/usb-ITEAD_SONOFF_Zigbee_3.0_USB_Dongle_Plus_V2_<serial>-if00
```

Use the path in `/dev/serial/by-id/`, because `/dev/ttyACM0` can change after a
reboot. Inside the container, the device is always `/dev/ttyACM0`. Without the
variable, the container gets `/dev/null` in its place.

In HA, add the ZHA integration with the port `/dev/ttyACM0`. For a ZBDongle-E,
select the radio type `EZSP`. If the dongle already holds a network that you
want to keep, select `Keep current network settings`. If you form a new
network, you must pair each device again.

## DNS

The container uses `1.1.1.1` as its DNS server by default. To use a local DNS
server (for example Pi-hole), set `HOME_ASSISTANT_DNS` in `.env` to its IP
address. If the host has no working `/etc/resolv.conf`, a new container cannot
resolve any name without this setting.

## Discovery

HA runs on the `srv` bridge network, so mDNS discovery does not find devices on
the LAN. Add them by IP address:

- Google Cast: enter the device IP addresses as known hosts.
- iRobot Roomba: enter only the IP address as the host, without `http://`.

## Dashboards

The dashboards are YAML files in `dashboards/`. The container mounts this
directory read-only at `/config/dashboards`, and `configuration.yaml` lists
each dashboard under `lovelace.dashboards`. A new HA service shows them at its
first start.

You cannot edit these dashboards in the HA UI. To change a dashboard, edit its
file and reload the page in your browser. To add a dashboard, add its file
and an entry in `configuration.yaml`, then restart HA. Each dashboard key must
contain a hyphen, for example `stove-living-room`.

The dashboards use the entity IDs of this installation. In a new installation,
a card shows a warning until a device with the same entity ID exists.
