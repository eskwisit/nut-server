# Nut-server

Slim Docker image featuring embedded Nut server from [blawar/nut](https://github.com/blawar/nut) latest release that works for most.

## Features

- Thin Docker image.
- Very low memory usage.
- Designed to work on amd64 arch (Linux, Unix).
- Auto refresh of titles directory.
- Zero config bundle.
- Seamless integration for [Tinfoil](https://tinfoil.io/).
- **Improved security:** Runs as a non-root user.

## Usage

```bash
# Pull image from Docker hub
docker pull eskwisit/nut-server

# Run image
# Ensure your local titles directory is accessible by the 'nut' user (UID 1000)
docker run -d --name=nut-server -v /path/to/titles:/titles:rw eskwisit/nut-server
```

## Volumes

If you need to tune the configuration, you can mount titles, conf and NSPOUT volumes.

```bash
-v /path/to/titles:/titles:rw # For titles
-v /path/to/conf:/app/conf:rw # For config files
-v /path/to/_NSPOUT:/app/_NSPOUT/:rw # For NSP out
```

*Note: Since the container runs as a non-root user (UID 1000), you may need to adjust the permissions of your host folders to ensure the container can read/write them.*
