# rtest

rtest is a remote test runner. You run `rtest go test ./...` on your laptop,
the test runs in this container over SSH, and the exit status comes back.

The image, the `rtest` client, the agent skill and the full documentation live
in the rtest repository: <https://github.com/tomMoulard/rtest>.

## Set up the service

1. Add the SSH public keys that can run tests:

   ```bash
   mkdir -p rtest/conf
   cat ~/.ssh/id_ed25519.pub >> rtest/conf/authorized_keys
   ```

2. Start the service:

   ```bash
   docker-compose up -d rtest
   ```

3. On your laptop, install the client and add the server to `~/.ssh/config`.
   See "Install the client" in the rtest repository.

   ```text
   Host rtest
     HostName <this server>
     Port 2222
     User runner
   ```

4. Make sure that the client reaches the server:

   ```bash
   rtest --info
   ```

## Configuration

| Variable | Default | Effect |
|---|---|---|
| `RTEST_IMAGE_VERSION` | `latest` | Tag of the `tommoulard/rtest` image. |
| `RTEST_SSH_PORT` | `2222` | Host port for SSH. |
| `RTEST_DNS` | `1.1.1.1` | DNS server for the tests and the inner Docker engine. |
| `RTEST_COPY_MODE` | `copy` | `copy` or `hardlink`, see "Cache" in the rtest repository. |
| `RTEST_MAX_RUNS` | CPU count | The most runs at the same time. Other runs wait in a queue. |
| `RTEST_MIN_FREE_MEMORY_MB` | `1024` | A new run waits while less memory is free. |
| `RTEST_MAX_LOAD` | CPU count | A new run waits while the load average is at or above this value. |
| `RTEST_SOURCE_TTL_DAYS` | `14` | Days before the janitor deletes an unused project mirror. |
| `RTEST_DOCKER_PRUNE_UNTIL` | `72h` | Age of the Docker objects that the janitor deletes. `off` disables it. |

## Notes

- Traefik does not route this service. SSH carries no host name, so the
  service publishes its own port.
- The container is privileged, because Docker runs inside it. A privileged
  container has root access to the host. Give SSH access only to people that
  you trust with root on this host.
- The service has its own `rtest` network. Tests do not reach the services on
  the `srv` network.
- `rtest/data/work` holds the project mirrors and the package caches. The
  `rtest-docker` volume holds the images of the inner Docker engine. Both grow
  with use. The janitor in the container deletes old data.
