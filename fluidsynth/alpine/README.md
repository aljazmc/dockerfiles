# aljazmc/fluidsynth-alpine

FluidSynth with a General MIDI soundfont and FFmpeg on Alpine Linux, for rendering MIDI files to audio.

[![Docker pulls](https://img.shields.io/docker/pulls/aljazmc/fluidsynth-alpine?logo=docker&logoColor=white)](https://hub.docker.com/r/aljazmc/fluidsynth-alpine)
[![Image size](https://img.shields.io/docker/image-size/aljazmc/fluidsynth-alpine/latest?logo=docker&logoColor=white)](https://hub.docker.com/r/aljazmc/fluidsynth-alpine/tags)
[![Version](https://img.shields.io/docker/v/aljazmc/fluidsynth-alpine?sort=semver&logo=docker&logoColor=white)](https://hub.docker.com/r/aljazmc/fluidsynth-alpine/tags)
[![platforms: amd64 | arm64](https://img.shields.io/badge/platforms-amd64%20%7C%20arm64-2496ed?logo=docker&logoColor=white)](https://github.com/aljazmc/dockerfiles#building-and-testing)
[![Alpine: 3.25.1](https://img.shields.io/badge/Alpine-3.25.1-0d597f?logo=alpinelinux&logoColor=white)](https://hub.docker.com/_/alpine)
[![FluidSynth: 2.6.3](https://img.shields.io/badge/FluidSynth-2.6.3-2f6db5)](https://github.com/FluidSynth/fluidsynth/blob/master/LICENSE)
[![FluidSynth license: LGPL-2.1-or-later](https://img.shields.io/badge/FluidSynth%20license-LGPL--2.1--or--later-blue)](#license)
[![CI](https://github.com/aljazmc/dockerfiles/actions/workflows/ci.yml/badge.svg)](https://github.com/aljazmc/dockerfiles/actions/workflows/ci.yml)
[![passwordless doas: development only](https://img.shields.io/badge/passwordless%20doas-development%20only-e05d44)](#intended-use)
[![Dockerfile license: MIT](https://img.shields.io/badge/Dockerfile%20license-MIT-blue)](https://github.com/aljazmc/dockerfiles/blob/main/LICENSE)

[Docker Hub](https://hub.docker.com/r/aljazmc/fluidsynth-alpine) · [Source](https://github.com/aljazmc/dockerfiles/tree/main/fluidsynth/alpine) · [All images](https://github.com/aljazmc/dockerfiles)

## Intended use

> **Notice:** This image is intended for development, testing and continuous integration only. Its default user, `fluidsynth`, may run any command as root through `doas` without a password, so the user account inside the container does not limit what a process can do. The image is not intended for production use: do not use it to run services that are reachable from untrusted networks, and do not rely on the container user as a security boundary.

## Overview

| | |
|---|---|
| **Base image** | `alpine:3.25.1` |
| **Software** | FluidSynth 2.6.3 (Alpine package) |
| **Also included** | TimGM6mb General MIDI soundfont (`/usr/share/soundfonts/default.sf2`, also in `$SOUNDFONT`), FFmpeg, Python 3 with NumPy, pytest and pip, bash, gcompat, ShellCheck 0.12.0, Ruff 0.17.7 (pip) |
| **User** | `fluidsynth` (uid 1000) with passwordless `doas` (`doas apk add ...`) |
| **Tags** | `latest`, `2.6.3`, `2.6.3-YYYYMMDD` |

## Quick start

Run in an empty directory; the commands work on the files of the current directory, mounted as the home directory of the container. [CI](https://github.com/aljazmc/dockerfiles/actions/workflows/ci.yml) runs these commands to check that they work.

<!-- quickstart setup
printf "MThd\000\000\000\006\000\000\000\001\000\140MTrk\000\000\000\014\000\220\074\100\140\200\074\100\000\377\057\000" > song.mid
-->

```sh
# open a shell, with the current directory as the home directory
docker run --rm -it -v .:/home/fluidsynth -w /home/fluidsynth aljazmc/fluidsynth-alpine

# render song.mid to song.wav with the bundled soundfont
docker run --rm -v .:/home/fluidsynth -w /home/fluidsynth aljazmc/fluidsynth-alpine fluidsynth -ni -F song.wav /usr/share/soundfonts/default.sf2 song.mid

# encode it to song.mp3 with FFmpeg
docker run --rm -v .:/home/fluidsynth -w /home/fluidsynth aljazmc/fluidsynth-alpine ffmpeg -i song.wav song.mp3
```

<!-- quickstart check
test -s song.wav
test -s song.mp3
-->

## Usage with Docker Compose

```
## docker-compose.yml file
services:
    fluidsynth:
        image: aljazmc/fluidsynth-alpine
        user: ${UID:-1000}:${GID:-1000}
        working_dir: /home/fluidsynth
        volumes:
            - .:/home/fluidsynth
            - /home/$USER/.Xauthority:/home/fluidsynth/.Xauthority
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
            HOME: /home/fluidsynth
            XDG_RUNTIME_DIR: /run/user/1000
        network_mode: host

## start container shell
docker compose run --rm fluidsynth sh -c "sh"

## render song.mid to song.mp3
docker compose run --rm fluidsynth sh -c "fluidsynth -ni -F song.wav /usr/share/soundfonts/default.sf2 song.mid && ffmpeg -i song.wav song.mp3"
```

## Notes

- The container user needs the host's `render`, `video` and `audio` groups (`group_add`) to use the GPU and the sound card. Without them, apps fall back to software rendering. The group ids differ between distributions: `stat -c %g /dev/dri/renderD128 /dev/dri/card0 /dev/snd/controlC0`.
- There is no X server or audio server inside the container. Apps use the host's X server (`DISPLAY`, `/tmp/.X11-unix`) and the host's PipeWire/PulseAudio (`XDG_RUNTIME_DIR`).
- Alpine Linux uses musl instead of glibc. `gcompat` lets simple binaries built on glibc distributions (e.g. Debian, Ubuntu, Fedora) run here, but not all of them: prefer Alpine packages or programs built on Alpine.
- The default General MIDI soundfont is `/usr/share/soundfonts/default.sf2` (TimGM6mb).
- The `SOUNDFONT` environment variable points to the default soundfont (`/usr/share/soundfonts/default.sf2`). Override it with `-e SOUNDFONT=/path/to/soundfont.sf2`.
- `bash` and `findutils` (GNU `find`) are included for bash scripts that use `find -printf`.

## Tags

- `latest`: the newest build.
- `2.6.3`: the FluidSynth version in the image, e.g. `aljazmc/fluidsynth-alpine:2.6.3`. Use it to stay on a known version.
- `2.6.3-YYYYMMDD`: the same version, built on that date (UTC), e.g. `2.6.3-20261212`. Every build receives its own tag. To obtain exactly the same image again, pin the digest as well (`<tag>@sha256:...`), since a rebuild on the same day overwrites the tag.
- FluidSynth is the Alpine `fluidsynth` package, pinned with `FLUIDSYNTH_VERSION` in the Dockerfile (`fluidsynth~2.6.3`).

## License

The Dockerfile, the scripts and this README are part of [aljazmc/dockerfiles](https://github.com/aljazmc/dockerfiles), released under the [MIT License](https://github.com/aljazmc/dockerfiles/blob/main/LICENSE).

The software in the image keeps its own license:

| Software | License | In the image |
|---|---|---|
| [FluidSynth](https://github.com/FluidSynth/fluidsynth/blob/master/LICENSE) | LGPL-2.1-or-later | `apk info --license fluidsynth` |

Every other package keeps its license too: `apk info --license <package>` shows it on Alpine, `/usr/share/doc/<package>/copyright` on Debian.
