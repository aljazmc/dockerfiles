# aljazmc/chromium-alpine

Chromium with Node.js on Alpine, for browser tests with Playwright, with WebGL rendered in software.

[![Docker pulls](https://img.shields.io/docker/pulls/aljazmc/chromium-alpine?logo=docker&logoColor=white)](https://hub.docker.com/r/aljazmc/chromium-alpine)
[![Image size](https://img.shields.io/docker/image-size/aljazmc/chromium-alpine/latest?logo=docker&logoColor=white)](https://hub.docker.com/r/aljazmc/chromium-alpine/tags)
[![Version](https://img.shields.io/docker/v/aljazmc/chromium-alpine?sort=semver&logo=docker&logoColor=white)](https://hub.docker.com/r/aljazmc/chromium-alpine/tags)
[![platforms: amd64 | arm64](https://img.shields.io/badge/platforms-amd64%20%7C%20arm64-2496ed?logo=docker&logoColor=white)](https://github.com/aljazmc/dockerfiles#building-and-testing)
[![Alpine: 3.25.1](https://img.shields.io/badge/Alpine-3.25.1-0d597f?logo=alpinelinux&logoColor=white)](https://hub.docker.com/_/alpine)
[![Chromium: 159.0.8154.58](https://img.shields.io/badge/Chromium-159.0.8154.58-4285f4?logo=googlechrome&logoColor=white)](https://www.chromium.org/)
[![Chromium license: BSD-3-Clause](https://img.shields.io/badge/Chromium%20license-BSD--3--Clause-blue)](#license)
[![CI](https://github.com/aljazmc/dockerfiles/actions/workflows/ci.yml/badge.svg)](https://github.com/aljazmc/dockerfiles/actions/workflows/ci.yml)
[![passwordless doas: development only](https://img.shields.io/badge/passwordless%20doas-development%20only-e05d44)](#intended-use)
[![Dockerfile license: MIT](https://img.shields.io/badge/Dockerfile%20license-MIT-blue)](https://github.com/aljazmc/dockerfiles/blob/main/LICENSE)

[Docker Hub](https://hub.docker.com/r/aljazmc/chromium-alpine) · [Source](https://github.com/aljazmc/dockerfiles/tree/main/chromium/alpine) · [All images](https://github.com/aljazmc/dockerfiles)

## Intended use

> **Notice:** This image is intended for development, testing and continuous integration only. Its default user, `node`, may run any command as root through `doas` without a password (inherited from the Node.js image it is built on), so the user account inside the container does not limit what a process can do. The image is not intended for production use: do not use it to run services that are reachable from untrusted networks, and do not rely on the container user as a security boundary.

## Overview

| | |
|---|---|
| **Base image** | `aljazmc/node-alpine:26.15.0` (Alpine 3.25) |
| **Software** | Chromium 159.0.8154.58 (Alpine package) with SwiftShader |
| **Also included** | Node.js 26.15.0 with Corepack, npm, Yarn (through Corepack), bash, gcompat, git, ShellCheck 0.12.0, the FreeFont fonts |
| **User** | `node` (uid 1000) with passwordless `doas` (`doas apk add ...`) |
| **Tags** | `latest`, `159.0.8154.58`, `159.0.8154.58-YYYYMMDD` (the version of Chromium) |

## Quick start

Run in an empty directory; the commands work on the files of the current directory, mounted as the home directory of the container. [CI](https://github.com/aljazmc/dockerfiles/actions/workflows/ci.yml) runs these commands to check that they work.

```sh
# open a shell, with the current directory as the home directory
docker run --rm -it -v .:/home/node -w /home/node aljazmc/chromium-alpine

# the versions of Chromium and Node.js
docker run --rm aljazmc/chromium-alpine sh -c "chromium --version && node --version"

# take a screenshot of a page, page.png
docker run --rm -v .:/home/node -w /home/node aljazmc/chromium-alpine chromium --headless --no-sandbox --screenshot=page.png "data:text/html,<h1>Hello</h1>"
```

<!-- quickstart check
test -s page.png
-->

## Usage with Playwright

Give Playwright the Chromium of the image, in `playwright.config.ts`:

```ts
use: {
    launchOptions: {
        executablePath: "/usr/bin/chromium",
        // WebGL without a GPU
        args: ["--use-angle=swiftshader", "--enable-unsafe-swiftshader"],
    },
},
```

## Usage with Docker Compose

```
## docker-compose.yml file
services:
    chromium:
        image: aljazmc/chromium-alpine
        working_dir: /home/node
        volumes:
            - .:/home/node
        environment:
            HOME: /home/node
            NODE_ENV: development
        network_mode: host

## run the Playwright tests of a project
docker compose run --rm chromium yarn playwright test
```

## Notes

- It is [aljazmc/node-alpine](https://github.com/aljazmc/dockerfiles/tree/main/node/alpine) with Chromium; Chromium and SwiftShader are the Alpine packages `chromium` and `chromium-swiftshader`.
- Alpine Linux uses musl instead of glibc. `gcompat` lets simple binaries built on glibc distributions (e.g. Debian, Ubuntu, Fedora) run here, but not all of them: prefer Alpine packages or programs built on Alpine. The Chromium that Playwright downloads starts, but failed e2e tests; use the one of the image, as above.
- The `Failed to connect to the bus` messages are harmless: there is no D-Bus in the container.
- Chromium's sandbox needs privileges that containers do not have, so start it with `--no-sandbox`, which Playwright does by default, and only open pages you trust.

## Tags

- `latest`: the newest build.
- `159.0.8154.58`: the Chromium version in the image, e.g. `aljazmc/chromium-alpine:159.0.8154.58`. Use it to stay on a known version.
- `159.0.8154.58-YYYYMMDD`: the same version, built on that date (UTC), e.g. `159.0.8154.58-20261217`. Every build receives its own tag. To obtain exactly the same image again, pin the digest as well (`<tag>@sha256:...`), since a rebuild on the same day overwrites the tag.
- Chromium is not pinned: every build takes the newest one of Alpine 3.25, which replaces the ones before it for security.

## License

The Dockerfile, the scripts and this README are part of [aljazmc/dockerfiles](https://github.com/aljazmc/dockerfiles), released under the [MIT License](https://github.com/aljazmc/dockerfiles/blob/main/LICENSE).

The software in the image keeps its own license:

| Software | License | In the image |
|---|---|---|
| [Chromium](https://chromium.googlesource.com/chromium/src/+/main/LICENSE) | BSD-3-Clause and others | `apk info --license chromium` |
| [Node.js](https://github.com/nodejs/node/blob/main/LICENSE) | MIT | `/usr/local/LICENSE` |

Every other package keeps its license too: `apk info --license <package>` shows it on Alpine, `/usr/share/doc/<package>/copyright` on Debian.
