# aljazmc/gimp-debian

GIMP on Debian, for painting and converting images with Python scripts without a window.

[![Docker pulls](https://img.shields.io/docker/pulls/aljazmc/gimp-debian?logo=docker&logoColor=white)](https://hub.docker.com/r/aljazmc/gimp-debian)
[![Image size](https://img.shields.io/docker/image-size/aljazmc/gimp-debian/latest?logo=docker&logoColor=white)](https://hub.docker.com/r/aljazmc/gimp-debian/tags)
[![Version](https://img.shields.io/docker/v/aljazmc/gimp-debian?sort=semver&logo=docker&logoColor=white)](https://hub.docker.com/r/aljazmc/gimp-debian/tags)
[![platforms: amd64 | arm64](https://img.shields.io/badge/platforms-amd64%20%7C%20arm64-2496ed?logo=docker&logoColor=white)](https://github.com/aljazmc/dockerfiles#building-and-testing)
[![Debian: 13.8](https://img.shields.io/badge/Debian-13.8-a81d33?logo=debian&logoColor=white)](https://hub.docker.com/_/debian)
[![GIMP: 3.0.4](https://img.shields.io/badge/GIMP-3.0.4-5c5543?logo=gimp&logoColor=white)](https://www.gimp.org/about/COPYING)
[![GIMP license: GPL-3.0-or-later](https://img.shields.io/badge/GIMP%20license-GPL--3.0--or--later-blue)](#license)
[![CI](https://github.com/aljazmc/dockerfiles/actions/workflows/ci.yml/badge.svg)](https://github.com/aljazmc/dockerfiles/actions/workflows/ci.yml)
[![passwordless sudo: development only](https://img.shields.io/badge/passwordless%20sudo-development%20only-e05d44)](#intended-use)
[![Dockerfile license: MIT](https://img.shields.io/badge/Dockerfile%20license-MIT-blue)](https://github.com/aljazmc/dockerfiles/blob/main/LICENSE)

[Docker Hub](https://hub.docker.com/r/aljazmc/gimp-debian) · [Source](https://github.com/aljazmc/dockerfiles/tree/main/gimp/debian) · [All images](https://github.com/aljazmc/dockerfiles)

## Intended use

> **Notice:** This image is intended for development, testing and continuous integration only. Its default user, `gimp`, may run any command as root through `sudo` without a password, so the user account inside the container does not limit what a process can do. The image is not intended for production use: do not use it to run services that are reachable from untrusted networks, and do not rely on the container user as a security boundary.

## Overview

| | |
|---|---|
| **Base image** | `debian:13.8` |
| **Software** | GIMP 3.0.4 (Debian package) |
| **Also included** | its Python plug-in support, Ghostscript, the AVIF and HEIF encoders, Python 3 with PyGObject, Pillow, pytest and pip, DejaVu fonts, Xvfb (`xvfb-run`), ImageMagick (`import -window root shot.png`: screenshots of the virtual display), bash, ShellCheck 0.12.0, Ruff 0.17.7 (pip); `$GIMP` names the console, `gimp-console` |
| **User** | `gimp` (uid 1000) with passwordless `sudo` (`sudo apt-get install ...`) |
| **Tags** | `latest`, `3.0.4`, `3.0.4-YYYYMMDD` |

## Quick start

Run in an empty directory; the commands work on the files of the current directory, mounted as the home directory of the container. [CI](https://github.com/aljazmc/dockerfiles/actions/workflows/ci.yml) runs these commands to check that they work.

<!-- quickstart setup
python3 -c "import base64; open('picture.gif', 'wb').write(base64.b64decode('R0lGODlhAQABAIAAAP8AAAAAACwAAAAAAQABAAACAkQBADs='))"
-->

```sh
# open a shell, with the current directory as the home directory
docker run --rm -it -v .:/home/gimp -w /home/gimp aljazmc/gimp-debian

# convert picture.gif to picture.png
docker run --rm -v .:/home/gimp -w /home/gimp aljazmc/gimp-debian gimp-console -i -d -f -s -n --batch-interpreter=python-fu-eval -b "from gi.repository import Gimp, Gio; image = Gimp.file_load(Gimp.RunMode.NONINTERACTIVE, Gio.File.new_for_path('picture.gif')); Gimp.file_save(Gimp.RunMode.NONINTERACTIVE, image, Gio.File.new_for_path('picture.png'), None)" --quit
```

<!-- quickstart check
test -s picture.png
-->

## Usage with Docker Compose

```
## docker-compose.yml file
services:
    gimp:
        image: aljazmc/gimp-debian
        user: ${UID:-1000}:${GID:-1000}
        working_dir: /home/gimp
        volumes:
            - .:/home/gimp
        environment:
            HOME: /home/gimp

## start container shell
docker compose run --rm gimp sh -c "bash"

## print the version of GIMP
docker compose run --rm gimp sh -c "gimp-console --version"
```

## Notes

- `gimp-console` is GIMP without a user interface; its Python plug-ins need the system Python with PyGObject, which is included.
- GIMP 3.0.4 hung once in the ICO plug-in on a busy machine: give scripts a timeout.

## Tags

- `latest`: the newest build.
- `3.0.4`: the GIMP version in the image, e.g. `aljazmc/gimp-debian:3.0.4`. Use it to stay on a known version.
- `3.0.4-YYYYMMDD`: the same version, built on that date (UTC), e.g. `3.0.4-20261129`. Every build receives its own tag. To obtain exactly the same image again, pin the digest as well (`<tag>@sha256:...`), since a rebuild on the same day overwrites the tag.
- GIMP is the Debian `gimp` package, pinned with `GIMP_VERSION` in the Dockerfile (`3.0.4`).

## License

The Dockerfile, the scripts and this README are part of [aljazmc/dockerfiles](https://github.com/aljazmc/dockerfiles), released under the [MIT License](https://github.com/aljazmc/dockerfiles/blob/main/LICENSE).

The software in the image keeps its own license:

| Software | License | In the image |
|---|---|---|
| [GIMP](https://www.gimp.org/about/COPYING) | GPL-3.0-or-later | `/usr/share/doc/gimp/copyright` |

Every other package keeps its license too: `apk info --license <package>` shows it on Alpine, `/usr/share/doc/<package>/copyright` on Debian.
