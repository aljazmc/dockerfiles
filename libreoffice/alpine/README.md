# aljazmc/libreoffice-alpine

LibreOffice with fonts and Poppler on Alpine Linux, for converting documents without a window.

[![Docker pulls](https://img.shields.io/docker/pulls/aljazmc/libreoffice-alpine?logo=docker&logoColor=white)](https://hub.docker.com/r/aljazmc/libreoffice-alpine)
[![Image size](https://img.shields.io/docker/image-size/aljazmc/libreoffice-alpine/latest?logo=docker&logoColor=white)](https://hub.docker.com/r/aljazmc/libreoffice-alpine/tags)
[![Version](https://img.shields.io/docker/v/aljazmc/libreoffice-alpine?sort=semver&logo=docker&logoColor=white)](https://hub.docker.com/r/aljazmc/libreoffice-alpine/tags)
[![platforms: amd64 | arm64](https://img.shields.io/badge/platforms-amd64%20%7C%20arm64-2496ed?logo=docker&logoColor=white)](https://github.com/aljazmc/dockerfiles#building-and-testing)
[![Alpine: 3.25.1](https://img.shields.io/badge/Alpine-3.25.1-0d597f?logo=alpinelinux&logoColor=white)](https://hub.docker.com/_/alpine)
[![LibreOffice: 25.8.7.3](https://img.shields.io/badge/LibreOffice-25.8.7.3-18a303?logo=libreoffice&logoColor=white)](https://www.libreoffice.org/about-us/licenses/)
[![LibreOffice license: MPL-2.0](https://img.shields.io/badge/LibreOffice%20license-MPL--2.0-blue)](#license)
[![CI](https://github.com/aljazmc/dockerfiles/actions/workflows/ci.yml/badge.svg)](https://github.com/aljazmc/dockerfiles/actions/workflows/ci.yml)
[![passwordless doas: development only](https://img.shields.io/badge/passwordless%20doas-development%20only-e05d44)](#intended-use)
[![Dockerfile license: MIT](https://img.shields.io/badge/Dockerfile%20license-MIT-blue)](https://github.com/aljazmc/dockerfiles/blob/main/LICENSE)

[Docker Hub](https://hub.docker.com/r/aljazmc/libreoffice-alpine) · [Source](https://github.com/aljazmc/dockerfiles/tree/main/libreoffice/alpine) · [All images](https://github.com/aljazmc/dockerfiles)

## Intended use

> **Notice:** This image is intended for development, testing and continuous integration only. Its default user, `libreoffice`, may run any command as root through `doas` without a password, so the user account inside the container does not limit what a process can do. The image is not intended for production use: do not use it to run services that are reachable from untrusted networks, and do not rely on the container user as a security boundary.

## Overview

| | |
|---|---|
| **Base image** | `alpine:3.25.1` |
| **Software** | LibreOffice 25.8.7.3 (Alpine package) |
| **Also included** | Writer, Calc, Draw and Impress, the fonts DejaVu, Lato, Liberation, Noto Sans Mono, Quicksand, TeX Gyre, Tuffy and URW base 35, Poppler (`pdfinfo`, `pdftotext`, `pdffonts`), Python 3 with Pillow, pytest, pip and UNO (`import uno`, Python macros), curl, zip, unzip and xmllint for extensions, Xvfb (`xvfb-run`), ImageMagick (`import -window root shot.png`: screenshots of the virtual display), bash, gcompat, ShellCheck 0.12.0, Ruff 0.17.7 (pip) |
| **User** | `libreoffice` (uid 1000) with passwordless `doas` (`doas apk add ...`) |
| **Tags** | `latest`, `25.8.7.3`, `25.8.7.3-YYYYMMDD` |

## Quick start

Run in an empty directory; the commands work on the files of the current directory, mounted as the home directory of the container. [CI](https://github.com/aljazmc/dockerfiles/actions/workflows/ci.yml) runs these commands to check that they work.

<!-- quickstart setup
printf '<html><body><p>Hello</p></body></html>' > letter.html
-->

```sh
# open a shell, with the current directory as the home directory
docker run --rm -it -v .:/home/libreoffice -w /home/libreoffice aljazmc/libreoffice-alpine

# convert letter.html to letter.pdf
docker run --rm -v .:/home/libreoffice -w /home/libreoffice aljazmc/libreoffice-alpine soffice --headless --convert-to pdf:writer_web_pdf_Export letter.html

# print its pages
docker run --rm -v .:/home/libreoffice -w /home/libreoffice aljazmc/libreoffice-alpine pdfinfo letter.pdf
```

<!-- quickstart check
test -s letter.pdf
-->

## Usage with Docker Compose

```
## docker-compose.yml file
services:
    libreoffice:
        image: aljazmc/libreoffice-alpine
        user: ${UID:-1000}:${GID:-1000}
        working_dir: /home/libreoffice
        volumes:
            - .:/home/libreoffice
        environment:
            HOME: /home/libreoffice

## start container shell
docker compose run --rm libreoffice sh -c "sh"

## convert letter.odt to letter.pdf
docker compose run --rm libreoffice sh -c "soffice --headless --convert-to pdf letter.odt"
```

## Notes

- The fonts are the files of the Debian packages (`/usr/share/fonts/debian`, licenses in `/usr/share/licenses/debian-fonts`), so text wraps as in aljazmc/libreoffice-debian. Alpine packages no TeX Gyre, Quicksand or Tuffy.
- Give parallel conversions a profile of their own: `soffice -env:UserInstallation=file:///tmp/profile1 --headless ...`.
- Java is not included, so features that need it, e.g. some of Base, are missing.
- Alpine Linux uses musl instead of glibc. `gcompat` lets simple binaries built on glibc distributions (e.g. Debian, Ubuntu, Fedora) run here, but not all of them: prefer Alpine packages or programs built on Alpine.
- `bash` and `findutils` (GNU `find`) are included for bash scripts that use `find -printf`.

## Tags

- `latest`: the newest build.
- `25.8.7.3`: the LibreOffice version in the image, e.g. `aljazmc/libreoffice-alpine:25.8.7.3`. Use it to stay on a known version.
- `25.8.7.3-YYYYMMDD`: the same version, built on that date (UTC), e.g. `25.8.7.3-20261212`. Every build receives its own tag. To obtain exactly the same image again, pin the digest as well (`<tag>@sha256:...`), since a rebuild on the same day overwrites the tag.
- LibreOffice is the Alpine `libreoffice-writer` package, pinned to the 25.8 series with `LIBREOFFICE_VERSION` in the Dockerfile (`libreoffice-writer~25.8`).

## License

The Dockerfile, the scripts and this README are part of [aljazmc/dockerfiles](https://github.com/aljazmc/dockerfiles), released under the [MIT License](https://github.com/aljazmc/dockerfiles/blob/main/LICENSE).

The software in the image keeps its own license:

| Software | License | In the image |
|---|---|---|
| [LibreOffice](https://www.libreoffice.org/about-us/licenses/) | MPL-2.0 | `apk info --license libreoffice-writer` |

Every other package keeps its license too: `apk info --license <package>` shows it on Alpine, `/usr/share/doc/<package>/copyright` on Debian.
