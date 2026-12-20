# aljazmc/gimp-alpine

GIMP on Alpine Linux, for painting and converting images with Python scripts without a window.

[![Docker pulls](https://img.shields.io/docker/pulls/aljazmc/gimp-alpine?logo=docker&logoColor=white)](https://hub.docker.com/r/aljazmc/gimp-alpine)
[![Image size](https://img.shields.io/docker/image-size/aljazmc/gimp-alpine/latest?logo=docker&logoColor=white)](https://hub.docker.com/r/aljazmc/gimp-alpine/tags)
[![Version](https://img.shields.io/docker/v/aljazmc/gimp-alpine?sort=semver&logo=docker&logoColor=white)](https://hub.docker.com/r/aljazmc/gimp-alpine/tags)
[![platforms: amd64 | arm64](https://img.shields.io/badge/platforms-amd64%20%7C%20arm64-2496ed?logo=docker&logoColor=white)](https://github.com/aljazmc/dockerfiles#building-and-testing)
[![Alpine: 3.25.1](https://img.shields.io/badge/Alpine-3.25.1-0d597f?logo=alpinelinux&logoColor=white)](https://hub.docker.com/_/alpine)
[![GIMP: 3.2.4](https://img.shields.io/badge/GIMP-3.2.4-5c5543?logo=gimp&logoColor=white)](https://www.gimp.org/about/COPYING)
[![GIMP license: GPL-3.0-or-later](https://img.shields.io/badge/GIMP%20license-GPL--3.0--or--later-blue)](#license)
[![CI](https://github.com/aljazmc/dockerfiles/actions/workflows/ci.yml/badge.svg)](https://github.com/aljazmc/dockerfiles/actions/workflows/ci.yml)
[![passwordless doas: development only](https://img.shields.io/badge/passwordless%20doas-development%20only-e05d44)](#intended-use)
[![Dockerfile license: MIT](https://img.shields.io/badge/Dockerfile%20license-MIT-blue)](https://github.com/aljazmc/dockerfiles/blob/main/LICENSE)

[Docker Hub](https://hub.docker.com/r/aljazmc/gimp-alpine) · [Source](https://github.com/aljazmc/dockerfiles/tree/main/gimp/alpine) · [All images](https://github.com/aljazmc/dockerfiles)

## Intended use

> **Notice:** This image is intended for development, testing and continuous integration only. Its default user, `gimp`, may run any command as root through `doas` without a password, so the user account inside the container does not limit what a process can do. The image is not intended for production use: do not use it to run services that are reachable from untrusted networks, and do not rely on the container user as a security boundary.

## Overview

| | |
|---|---|
| **Base image** | `alpine:3.25.1` |
| **Software** | GIMP 3.2.4 (Alpine package) |
| **Also included** | its Python plug-in support, Ghostscript, the AVIF and HEIF encoders, Python 3 with PyGObject, Pillow, pytest and pip, DejaVu fonts, Xvfb (`xvfb-run`), ImageMagick (`import -window root shot.png`: screenshots of the virtual display), bash, gcompat, ShellCheck 0.12.0, Ruff 0.17.7 (pip); `$GIMP` names the console, `gimp-console` |
| **User** | `gimp` (uid 1000) with passwordless `doas` (`doas apk add ...`) |
| **Tags** | `latest`, `3.2.4`, `3.2.4-YYYYMMDD` |

## Quick start

Run in an empty directory; the commands work on the files of the current directory, mounted as the home directory of the container. [CI](https://github.com/aljazmc/dockerfiles/actions/workflows/ci.yml) runs these commands to check that they work.

<!-- quickstart setup
python3 -c "import base64; open('picture.gif', 'wb').write(base64.b64decode('R0lGODlhAQABAIAAAP8AAAAAACwAAAAAAQABAAACAkQBADs='))"
-->

```sh
# open a shell, with the current directory as the home directory
docker run --rm -it -v .:/home/gimp -w /home/gimp aljazmc/gimp-alpine

# convert picture.gif to picture.png
docker run --rm -v .:/home/gimp -w /home/gimp aljazmc/gimp-alpine gimp-console -i -d -f -s -n --batch-interpreter=python-fu-eval -b "from gi.repository import Gimp, Gio; image = Gimp.file_load(Gimp.RunMode.NONINTERACTIVE, Gio.File.new_for_path('picture.gif')); Gimp.file_save(Gimp.RunMode.NONINTERACTIVE, image, Gio.File.new_for_path('picture.png'), None)" --quit
```

<!-- quickstart check
test -s picture.png
-->

## Usage with Docker Compose

```
## docker-compose.yml file
services:
    gimp:
        image: aljazmc/gimp-alpine
        user: ${UID:-1000}:${GID:-1000}
        working_dir: /home/gimp
        volumes:
            - .:/home/gimp
        environment:
            HOME: /home/gimp

## start container shell
docker compose run --rm gimp sh -c "sh"

## print the version of GIMP
docker compose run --rm gimp sh -c "gimp-console --version"
```

## Notes

- Alpine builds GIMP without some file formats: there is no PostScript (`ps`, `eps`), FITS, QOI or ASCII art (`txt`) plug-in, and no OpenEXR. aljazmc/gimp-debian has them all.
- `gimp-console` is GIMP without a user interface; its Python plug-ins need the system Python with PyGObject, which is included.
- Alpine Linux uses musl instead of glibc. `gcompat` lets simple binaries built on glibc distributions (e.g. Debian, Ubuntu, Fedora) run here, but not all of them: prefer Alpine packages or programs built on Alpine.
- `bash` and `findutils` (GNU `find`) are included for bash scripts that use `find -printf`.

## Tags

- `latest`: the newest build.
- `3.2.4`: the GIMP version in the image, e.g. `aljazmc/gimp-alpine:3.2.4`. Use it to stay on a known version.
- `3.2.4-YYYYMMDD`: the same version, built on that date (UTC), e.g. `3.2.4-20261212`. Every build receives its own tag. To obtain exactly the same image again, pin the digest as well (`<tag>@sha256:...`), since a rebuild on the same day overwrites the tag.
- GIMP is the Alpine `gimp` package, pinned to the 3.2 series with `GIMP_VERSION` in the Dockerfile (`gimp~3.2`).

## License

The Dockerfile, the scripts and this README are part of [aljazmc/dockerfiles](https://github.com/aljazmc/dockerfiles), released under the [MIT License](https://github.com/aljazmc/dockerfiles/blob/main/LICENSE).

The software in the image keeps its own license:

| Software | License | In the image |
|---|---|---|
| [GIMP](https://www.gimp.org/about/COPYING) | GPL-3.0-or-later | `apk info --license gimp` |

Every other package keeps its license too: `apk info --license <package>` shows it on Alpine, `/usr/share/doc/<package>/copyright` on Debian.
