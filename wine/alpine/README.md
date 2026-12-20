# aljazmc/wine-alpine

The development release of Wine on Alpine Linux, for running 32-bit and 64-bit Windows applications.

[![Docker pulls](https://img.shields.io/docker/pulls/aljazmc/wine-alpine?logo=docker&logoColor=white)](https://hub.docker.com/r/aljazmc/wine-alpine)
[![Image size](https://img.shields.io/docker/image-size/aljazmc/wine-alpine/latest?logo=docker&logoColor=white)](https://hub.docker.com/r/aljazmc/wine-alpine/tags)
[![Version](https://img.shields.io/docker/v/aljazmc/wine-alpine?sort=semver&logo=docker&logoColor=white)](https://hub.docker.com/r/aljazmc/wine-alpine/tags)
[![platforms: amd64 | arm64](https://img.shields.io/badge/platforms-amd64%20%7C%20arm64-2496ed?logo=docker&logoColor=white)](https://github.com/aljazmc/dockerfiles#building-and-testing)
[![Alpine: 3.25.1](https://img.shields.io/badge/Alpine-3.25.1-0d597f?logo=alpinelinux&logoColor=white)](https://hub.docker.com/_/alpine)
[![Wine: 11.21](https://img.shields.io/badge/Wine-11.21-800000?logo=wine&logoColor=white)](https://www.winehq.org/license)
[![Wine license: LGPL-2.1-or-later](https://img.shields.io/badge/Wine%20license-LGPL--2.1--or--later-blue)](#license)
[![CI](https://github.com/aljazmc/dockerfiles/actions/workflows/ci.yml/badge.svg)](https://github.com/aljazmc/dockerfiles/actions/workflows/ci.yml)
[![passwordless doas: development only](https://img.shields.io/badge/passwordless%20doas-development%20only-e05d44)](#intended-use)
[![Dockerfile license: MIT](https://img.shields.io/badge/Dockerfile%20license-MIT-blue)](https://github.com/aljazmc/dockerfiles/blob/main/LICENSE)

[Docker Hub](https://hub.docker.com/r/aljazmc/wine-alpine) · [Source](https://github.com/aljazmc/dockerfiles/tree/main/wine/alpine) · [All images](https://github.com/aljazmc/dockerfiles)

## Intended use

> **Notice:** This image is intended for development, testing and continuous integration only. Its default user, `wine`, may run any command as root through `doas` without a password, so the user account inside the container does not limit what a process can do. The image is not intended for production use: do not use it to run services that are reachable from untrusted networks, and do not rely on the container user as a security boundary.

## Overview

| | |
|---|---|
| **Base image** | `alpine:3.25.1` |
| **Software** | Wine 11.21 (Alpine package, development release) |
| **Also included** | Mesa, Vulkan, SDL2, GnuTLS, PipeWire ALSA plugin, gcompat, Xvfb, ImageMagick (`import -window root shot.png`: screenshots of the virtual display), ShellCheck 0.12.0 |
| **User** | `wine` (uid 1000) with passwordless `doas` (`doas apk add ...`) |
| **Tags** | `latest`, `11.21`, `11.21-YYYYMMDD` |

## Quick start

Run in an empty directory; the commands work on the files of the current directory, mounted as the home directory of the container. [CI](https://github.com/aljazmc/dockerfiles/actions/workflows/ci.yml) runs these commands to check that they work.

```sh
# open a shell, with the current directory as the home directory
docker run --rm -it -v .:/home/wine -w /home/wine aljazmc/wine-alpine

# the Wine version
docker run --rm aljazmc/wine-alpine wine --version

# run a Windows command, without a display
docker run --rm aljazmc/wine-alpine wine cmd /c "echo Hello from cmd.exe"
```

## Usage with Docker Compose

```
## docker-compose.yml file
services:
    wine:
        image: aljazmc/wine-alpine
        user: ${UID:-1000}:${GID:-1000}
        working_dir: /home/wine
        volumes:
            - .:/home/wine
            - /home/$USER/.Xauthority:/home/wine/.Xauthority
            - $XDG_RUNTIME_DIR:/run/user/1000
            - /tmp/.X11-unix:/tmp/.X11-unix
            - /var/lib/dbus/machine-id:/var/lib/dbus/machine-id
        devices:
            - /dev/dri:/dev/dri
            - /dev/snd:/dev/snd
        group_add:
            - "992" # render group: stat -c %g /dev/dri/renderD128
            - "44"  # video group: stat -c %g /dev/dri/card0
            - "29"  # audio group: stat -c %g /dev/snd/controlC0
        environment:
            DISPLAY: $DISPLAY
            HOME: /home/wine
            XDG_RUNTIME_DIR: /run/user/1000
        network_mode: host

## start container shell
docker compose run --rm wine sh -c "sh"

## use shell inside the container to print environment variables
docker compose run --rm wine sh -c "printenv"
```

## Without a display

Windows programs that open a window need a display, also in CI. `xvfb-run` starts the command on a virtual X server:

```sh
# open Notepad for five seconds, on a virtual display
docker run --rm --init -e WINEDLLOVERRIDES="mscoree,mshtml=" aljazmc/wine-alpine xvfb-run -a sh -c "wineboot; wine notepad & sleep 5; wineserver -k"
```

- `--init` is needed when `xvfb-run` is the only command of the container: as process 1 it waits forever for the signal that the X server is ready. With Docker Compose, set `init: true`.
- A Wine server that was started without a display keeps running without one for a while, and programs started then open no window: stop it first with `wineserver -k`.
- OpenGL is rendered by Mesa on the CPU.

## Notes

- Alpine Linux uses musl instead of glibc. `gcompat` lets simple binaries built on glibc distributions (e.g. Debian, Ubuntu, Fedora) run here, but not all of them: prefer Alpine packages or programs built on Alpine.
- The container user needs the host's `render`, `video` and `audio` groups (`group_add`) to use the GPU and the sound card. Without them, apps fall back to software rendering. The group ids differ between distributions: `stat -c %g /dev/dri/renderD128 /dev/dri/card0 /dev/snd/controlC0`.
- No X server or audio server runs inside the container, unless you start Xvfb ([Without a display](#without-a-display)). Apps use the host's X server (`DISPLAY`, `/tmp/.X11-unix`) and the host's PipeWire/PulseAudio (`XDG_RUNTIME_DIR`).
- On the first start of a new prefix Wine asks to install Wine Mono (needed for .NET applications) and Wine Gecko (needed for applications with an embedded browser). To skip both, set `WINEDLLOVERRIDES="mscoree,mshtml="`, e.g. `docker compose run --rm -e WINEDLLOVERRIDES="mscoree,mshtml=" wine sh -c "wineboot -i"`.
- 32-bit and 64-bit Windows applications are supported, with OpenGL and Vulkan (DXVK, VKD3D).

## Tags

- `latest`: the newest build.
- `11.21`: the Wine version in the image, e.g. `aljazmc/wine-alpine:11.21`. Use it to stay on a known version.
- `11.21-YYYYMMDD`: the same version, built on that date (UTC), e.g. `11.21-20261212`. Every build receives its own tag. To obtain exactly the same image again, pin the digest as well (`<tag>@sha256:...`), since a rebuild on the same day overwrites the tag.
- Wine is the Alpine `wine` package (a development release), pinned with `WINE_VERSION` in the Dockerfile (`wine~11.21`).

## License

The Dockerfile, the scripts and this README are part of [aljazmc/dockerfiles](https://github.com/aljazmc/dockerfiles), released under the [MIT License](https://github.com/aljazmc/dockerfiles/blob/main/LICENSE).

The software in the image keeps its own license:

| Software | License | In the image |
|---|---|---|
| [Wine](https://www.winehq.org/license) | LGPL-2.1-or-later | `apk info --license wine` |

Every other package keeps its license too: `apk info --license <package>` shows it on Alpine, `/usr/share/doc/<package>/copyright` on Debian.
