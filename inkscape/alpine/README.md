# aljazmc/inkscape-alpine

Inkscape with its Python extensions and import and export helpers on Alpine Linux, for converting and exporting drawings from the command line.

[![Docker pulls](https://img.shields.io/docker/pulls/aljazmc/inkscape-alpine?logo=docker&logoColor=white)](https://hub.docker.com/r/aljazmc/inkscape-alpine)
[![Image size](https://img.shields.io/docker/image-size/aljazmc/inkscape-alpine/latest?logo=docker&logoColor=white)](https://hub.docker.com/r/aljazmc/inkscape-alpine/tags)
[![Version](https://img.shields.io/docker/v/aljazmc/inkscape-alpine?sort=semver&logo=docker&logoColor=white)](https://hub.docker.com/r/aljazmc/inkscape-alpine/tags)
[![platforms: amd64 | arm64](https://img.shields.io/badge/platforms-amd64%20%7C%20arm64-2496ed?logo=docker&logoColor=white)](https://github.com/aljazmc/dockerfiles#building-and-testing)
[![Alpine: 3.25.1](https://img.shields.io/badge/Alpine-3.25.1-0d597f?logo=alpinelinux&logoColor=white)](https://hub.docker.com/_/alpine)
[![Inkscape: 1.4.2](https://img.shields.io/badge/Inkscape-1.4.2-000000?logo=inkscape&logoColor=white)](https://inkscape.org/about/license/)
[![Inkscape license: GPL-2.0-or-later](https://img.shields.io/badge/Inkscape%20license-GPL--2.0--or--later-blue)](#license)
[![CI](https://github.com/aljazmc/dockerfiles/actions/workflows/ci.yml/badge.svg)](https://github.com/aljazmc/dockerfiles/actions/workflows/ci.yml)
[![passwordless doas: development only](https://img.shields.io/badge/passwordless%20doas-development%20only-e05d44)](#intended-use)
[![Dockerfile license: MIT](https://img.shields.io/badge/Dockerfile%20license-MIT-blue)](https://github.com/aljazmc/dockerfiles/blob/main/LICENSE)

[Docker Hub](https://hub.docker.com/r/aljazmc/inkscape-alpine) · [Source](https://github.com/aljazmc/dockerfiles/tree/main/inkscape/alpine) · [All images](https://github.com/aljazmc/dockerfiles)

## Intended use

> **Notice:** This image is intended for development, testing and continuous integration only. Its default user, `inkscape`, may run any command as root through `doas` without a password, so the user account inside the container does not limit what a process can do. The image is not intended for production use: do not use it to run services that are reachable from untrusted networks, and do not rely on the container user as a security boundary.

## Overview

| | |
|---|---|
| **Base image** | `alpine:3.25.1` |
| **Software** | Inkscape 1.4.2 (Alpine package) |
| **Also included** | Python 3 extension modules, `inkex` on `PYTHONPATH`, pytest, pytest-xdist, CairoSVG, Shapely, pyclipper, pypdf, qrcode, fonttools, skia-pathops, svg.path, appdirs, curl, zip, unzip, xmllint and xsltproc for extensions, ImageMagick, optipng, pngquant, potrace, Ghostscript, Poppler (`pdffonts`, `pdftotext`, `pdftoppm`), qpdf, Typst, fig2dev, rsvg-convert, libwmf, aspell, the fonts DejaVu and Liberation, Ruby, xterm, gcompat, Xvfb, Pillow (`ImageGrab`: screenshots from Python), ShellCheck 0.12.0, Ruff 0.17.7 (pip) |
| **User** | `inkscape` (uid 1000) with passwordless `doas` (`doas apk add ...`) |
| **Tags** | `latest`, `1.4.2`, `1.4.2-YYYYMMDD` |

## Quick start

Run in an empty directory; the commands work on the files of the current directory, mounted as the home directory of the container. [CI](https://github.com/aljazmc/dockerfiles/actions/workflows/ci.yml) runs these commands to check that they work.

<!-- quickstart setup
printf '<svg xmlns="http://www.w3.org/2000/svg" width="200" height="100"><rect width="200" height="100" fill="#2496ed"/></svg>\n' > drawing.svg
-->

```sh
# open a shell, with the current directory as the home directory
docker run --rm -it -v .:/home/inkscape -w /home/inkscape aljazmc/inkscape-alpine

# export drawing.svg to drawing.pdf
docker run --rm -v .:/home/inkscape -w /home/inkscape aljazmc/inkscape-alpine inkscape drawing.svg -o drawing.pdf

# and to a 400 pixels wide drawing.png
docker run --rm -v .:/home/inkscape -w /home/inkscape aljazmc/inkscape-alpine inkscape drawing.svg -w 400 -o drawing.png
```

<!-- quickstart check
test -s drawing.pdf
test -s drawing.png
-->

## Usage with Docker Compose

```
## docker-compose.yml file
services:
    inkscape:
        image: aljazmc/inkscape-alpine
        user: ${UID:-1000}:${GID:-1000}
        working_dir: /home/inkscape
        volumes:
            - .:/home/inkscape
            - /home/$USER/.Xauthority:/home/inkscape/.Xauthority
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
            HOME: /home/inkscape
            XDG_RUNTIME_DIR: /run/user/1000
        network_mode: host

## start container shell
docker compose run --rm inkscape sh -c "sh"

## export drawing.svg to drawing.pdf
docker compose run --rm inkscape sh -c "inkscape drawing.svg --export-type=pdf"
```

## Without a display

Inkscape exports, queries and edits drawings without a display, but loads the actions of its extensions only with one. `xvfb-run` starts the command on a virtual X server:

```sh
# turn drawing.svg into shades of gray with the extension Color > Grayscale
docker run --rm --init -v .:/home/inkscape -w /home/inkscape aljazmc/inkscape-alpine xvfb-run -a inkscape drawing.svg --actions="select-all;org.inkscape.color.grayscale.noprefs;export-filename:gray.svg;export-do"
```

- `--init` is needed when `xvfb-run` is the only command of the container: as process 1 it waits forever for the signal that the X server is ready. With Docker Compose, set `init: true`.
- `inkscape --action-list` lists the actions. With `LC_ALL=C` of the image the list stops at the first description that is not ASCII: add `-e LC_ALL=C.UTF-8`.
- OpenGL is rendered by Mesa on the CPU.

## Notes

- The container user needs the host's `render`, `video` and `audio` groups (`group_add`) to use the GPU and the sound card. Without them, apps fall back to software rendering. The group ids differ between distributions: `stat -c %g /dev/dri/renderD128 /dev/dri/card0 /dev/snd/controlC0`.
- No X server or audio server runs inside the container, unless you start Xvfb ([Without a display](#without-a-display)). Apps use the host's X server (`DISPLAY`, `/tmp/.X11-unix`) and the host's PipeWire/PulseAudio (`XDG_RUNTIME_DIR`).
- Alpine Linux uses musl instead of glibc. `gcompat` lets simple binaries built on glibc distributions (e.g. Debian, Ubuntu, Fedora) run here, but not all of them: prefer Alpine packages or programs built on Alpine.
- Every bundled Python extension works, including the GTK based ones (`python3-gi`), plotter output (`pyserial`), web image import (`requests`), optimized SVG (`scour`) and the import/export helpers (`ghostscript`, `fig2dev`, `imagemagick`, `libwmf`, `rsvg-convert`).
- `scour` is installed with `pip` because Alpine only packages it in the testing repository.
- `bash` and `findutils` (GNU `find`) are included for bash scripts that use `find -printf`.

## Tags

- `latest`: the newest build.
- `1.4.2`: the Inkscape version in the image, e.g. `aljazmc/inkscape-alpine:1.4.2`. Use it to stay on a known version.
- `1.4.2-YYYYMMDD`: the same version, built on that date (UTC), e.g. `1.4.2-20261212`. Every build receives its own tag. To obtain exactly the same image again, pin the digest as well (`<tag>@sha256:...`), since a rebuild on the same day overwrites the tag.
- Inkscape is the Alpine `inkscape` package, pinned with `INKSCAPE_VERSION` in the Dockerfile (`inkscape~1.4.2`).

## License

The Dockerfile, the scripts and this README are part of [aljazmc/dockerfiles](https://github.com/aljazmc/dockerfiles), released under the [MIT License](https://github.com/aljazmc/dockerfiles/blob/main/LICENSE).

The software in the image keeps its own license:

| Software | License | In the image |
|---|---|---|
| [Inkscape](https://inkscape.org/about/license/) | GPL-2.0-or-later | `apk info --license inkscape`: GPL-2.0-or-later AND LGPL-2.1-or-later |
