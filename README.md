# Nut-server

Slim Docker image featuring embedded Nut server from [blawar/nut](https://github.com/blawar/nut) latest release that works for most.

## Features

- Thin Docker image.
- Very low memory usage.
- Designed to work on amd64 arch (Linux, Unix).
- Auto refresh of titles directory.
- Zero config bundle.
- Seamless integration for [Tinfoil](https://tinfoil.io/).

## Usage

```bash
# Pull image from Docker hub
docker pull eskwisit/nut-server

# Run image
docker run -d --name=nut-server -e NUT_PASSWORD=change-me -v /path/to/titles:/titles:rw eskwisit/nut-server
```

## Authentication

Nut requires HTTP basic auth for every request. The container creates
`conf/users.conf` on first start from `NUT_USERNAME` (defaults to `nut`) and
`NUT_PASSWORD`. If `NUT_PASSWORD` is unset, a random password is generated and
printed once to the container logs:

```bash
docker logs nut-server
```

Mount the conf volume or set both variables to keep the credentials stable
across container recreations. Nut sends credentials over plain HTTP, so expose
it on a trusted network or behind a TLS reverse proxy only.

Local drive access is disabled (`"enableLocalDriveAccess": 0` in `conf/nut.conf`)
so clients can only browse the configured title paths. Enabling it lets any
authenticated client read arbitrary files from the container.

## Volumes

If you need to tune the configuration, you can mount titles, conf and NSPOUT volumes.

```bash
-v /path/to/titles:/titles:rw # For titles
-v /path/to/conf:/root/nut/conf:rw # For config files
-v /path/to/_NSPOUT:/root/nut/_NSPOUT/:rw # For NSP out
```
