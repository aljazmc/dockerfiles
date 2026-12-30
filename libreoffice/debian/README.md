# aljazmc/libreoffice-debian

LibreOffice with fonts and Poppler on Debian, for converting documents without a window.

[![Docker pulls](https://img.shields.io/docker/pulls/aljazmc/libreoffice-debian?logo=docker&logoColor=white)](https://hub.docker.com/r/aljazmc/libreoffice-debian)
[![Image size](https://img.shields.io/docker/image-size/aljazmc/libreoffice-debian/latest?logo=docker&logoColor=white)](https://hub.docker.com/r/aljazmc/libreoffice-debian/tags)
[![Version](https://img.shields.io/docker/v/aljazmc/libreoffice-debian?sort=semver&logo=docker&logoColor=white)](https://hub.docker.com/r/aljazmc/libreoffice-debian/tags)
[![platforms: amd64 | arm64](https://img.shields.io/badge/platforms-amd64%20%7C%20arm64-2496ed?logo=docker&logoColor=white)](https://github.com/aljazmc/dockerfiles#building-and-testing)
[![Debian: 13.8](https://img.shields.io/badge/Debian-13.8-a81d33?logo=debian&logoColor=white)](https://hub.docker.com/_/debian)
[![LibreOffice: 26.8.3.1](https://img.shields.io/badge/LibreOffice-26.8.3.1-18a303?logo=libreoffice&logoColor=white)](https://www.libreoffice.org/about-us/licenses/)
[![LibreOffice license: MPL-2.0](https://img.shields.io/badge/LibreOffice%20license-MPL--2.0-blue)](#license)
[![CI](https://github.com/aljazmc/dockerfiles/actions/workflows/ci.yml/badge.svg)](https://github.com/aljazmc/dockerfiles/actions/workflows/ci.yml)
[![passwordless sudo: development only](https://img.shields.io/badge/passwordless%20sudo-development%20only-e05d44)](#intended-use)
[![Dockerfile license: MIT](https://img.shields.io/badge/Dockerfile%20license-MIT-blue)](https://github.com/aljazmc/dockerfiles/blob/main/LICENSE)

[Docker Hub](https://hub.docker.com/r/aljazmc/libreoffice-debian) · [Source](https://github.com/aljazmc/dockerfiles/tree/main/libreoffice/debian) · [All images](https://github.com/aljazmc/dockerfiles)

## Intended use

> **Notice:** This image is intended for development, testing and continuous integration only. Its default user, `libreoffice`, may run any command as root through `sudo` without a password, so the user account inside the container does not limit what a process can do. The image is not intended for production use: do not use it to run services that are reachable from untrusted networks, and do not rely on the container user as a security boundary.

## Overview

| | |
|---|---|
| **Base image** | `debian:13.8` |
| **Software** | LibreOffice 26.8.3.1 (Debian package) |
| **Also included** | Writer, Calc, Draw, Impress and Math, the dBase driver, English (US) spelling and hyphenation, the fonts DejaVu, Lato, Liberation, Noto Sans Mono, Quicksand, TeX Gyre, Tuffy and URW base 35, Poppler (`pdfinfo`, `pdftotext`, `pdffonts`), qpdf, Python 3 with Pillow, pytest, pytest-xdist, pip, odfpy, openpyxl, XlsxWriter, python-docx, pypdf, cryptography, lxml, ScriptForge and UNO (`import uno`, Python macros), curl, zip, unzip and xmllint for extensions, Xvfb (`xvfb-run`), PyVirtualDisplay, ImageMagick (`import -window root shot.png`: screenshots of the virtual display), bash, ShellCheck 0.12.0, Ruff 0.17.7 (pip) |
| **User** | `libreoffice` (uid 1000) with passwordless `sudo` (`sudo apt-get install ...`) |
| **Tags** | `latest`, `26.8.3.1`, `26.8.3.1-YYYYMMDD` |

## Quick start

Run in an empty directory; the commands work on the files of the current directory, mounted as the home directory of the container. [CI](https://github.com/aljazmc/dockerfiles/actions/workflows/ci.yml) runs these commands to check that they work.

<!-- quickstart setup
printf '<html><body><p>Hello</p></body></html>' > letter.html
-->

```sh
# open a shell, with the current directory as the home directory
docker run --rm -it -v .:/home/libreoffice -w /home/libreoffice aljazmc/libreoffice-debian

# convert letter.html to letter.pdf
docker run --rm -v .:/home/libreoffice -w /home/libreoffice aljazmc/libreoffice-debian soffice --headless --convert-to pdf:writer_web_pdf_Export letter.html

# print its pages
docker run --rm -v .:/home/libreoffice -w /home/libreoffice aljazmc/libreoffice-debian pdfinfo letter.pdf
```

<!-- quickstart check
test -s letter.pdf
-->

## Usage with Docker Compose

```
## docker-compose.yml file
services:
    libreoffice:
        image: aljazmc/libreoffice-debian
        user: ${UID:-1000}:${GID:-1000}
        working_dir: /home/libreoffice
        volumes:
            - .:/home/libreoffice
        environment:
            HOME: /home/libreoffice

## start container shell
docker compose run --rm libreoffice sh -c "bash"

## convert letter.odt to letter.pdf
docker compose run --rm libreoffice sh -c "soffice --headless --convert-to pdf letter.odt"
```

## Notes

- Give parallel conversions a profile of their own: `soffice -env:UserInstallation=file:///tmp/profile1 --headless ...`.
- Java is not included, so features that need it, e.g. some of Base, are missing.

## Tags

- `latest`: the newest build.
- `26.8.3.1`: the LibreOffice version in the image, e.g. `aljazmc/libreoffice-debian:26.8.3.1`. Use it to stay on a known version.
- `26.8.3.1-YYYYMMDD`: the same version, built on that date (UTC), e.g. `26.8.3.1-20261207`. Every build receives its own tag. To obtain exactly the same image again, pin the digest as well (`<tag>@sha256:...`), since a rebuild on the same day overwrites the tag.
- LibreOffice is the Debian `libreoffice-writer` package, pinned with `LIBREOFFICE_VERSION` in the Dockerfile (`26.8.3`).

## License

The Dockerfile, the scripts and this README are part of [aljazmc/dockerfiles](https://github.com/aljazmc/dockerfiles), released under the [MIT License](https://github.com/aljazmc/dockerfiles/blob/main/LICENSE).

The software in the image keeps its own license:

| Software | License | In the image |
|---|---|---|
| [LibreOffice](https://www.libreoffice.org/about-us/licenses/) | MPL-2.0 | `/usr/share/doc/libreoffice-writer/copyright` |
