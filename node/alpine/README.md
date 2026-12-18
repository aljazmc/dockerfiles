# aljazmc/node-alpine

Node.js with Corepack for Yarn Berry and pnpm on Alpine Linux, for JavaScript projects.

[![Docker pulls](https://img.shields.io/docker/pulls/aljazmc/node-alpine?logo=docker&logoColor=white)](https://hub.docker.com/r/aljazmc/node-alpine)
[![Image size](https://img.shields.io/docker/image-size/aljazmc/node-alpine/latest?logo=docker&logoColor=white)](https://hub.docker.com/r/aljazmc/node-alpine/tags)
[![Version](https://img.shields.io/docker/v/aljazmc/node-alpine?sort=semver&logo=docker&logoColor=white)](https://hub.docker.com/r/aljazmc/node-alpine/tags)
[![platforms: amd64 | arm64](https://img.shields.io/badge/platforms-amd64%20%7C%20arm64-2496ed?logo=docker&logoColor=white)](https://github.com/aljazmc/dockerfiles#building-and-testing)
[![Alpine: 3.25.1](https://img.shields.io/badge/Alpine-3.25.1-0d597f?logo=alpinelinux&logoColor=white)](https://hub.docker.com/_/alpine)
[![Node.js: 26.15.0](https://img.shields.io/badge/Node.js-26.15.0-5fa04e?logo=nodedotjs&logoColor=white)](https://github.com/nodejs/node/blob/main/LICENSE)
[![Node.js license: MIT](https://img.shields.io/badge/Node.js%20license-MIT-blue)](#license)
[![CI](https://github.com/aljazmc/dockerfiles/actions/workflows/ci.yml/badge.svg)](https://github.com/aljazmc/dockerfiles/actions/workflows/ci.yml)
[![passwordless doas: development only](https://img.shields.io/badge/passwordless%20doas-development%20only-e05d44)](#intended-use)
[![Dockerfile license: MIT](https://img.shields.io/badge/Dockerfile%20license-MIT-blue)](https://github.com/aljazmc/dockerfiles/blob/main/LICENSE)

[Docker Hub](https://hub.docker.com/r/aljazmc/node-alpine) · [Source](https://github.com/aljazmc/dockerfiles/tree/main/node/alpine) · [All images](https://github.com/aljazmc/dockerfiles)

## Intended use

> **Notice:** This image is intended for development, testing and continuous integration only. Its default user, `node`, may run any command as root through `doas` without a password, so the user account inside the container does not limit what a process can do. The image is not intended for production use: do not use it to run services that are reachable from untrusted networks, and do not rely on the container user as a security boundary.

## Overview

| | |
|---|---|
| **Base image** | `alpine:3.25.1` |
| **Software** | Node.js 26.15.0 (unofficial musl build, sha256 checked) with Corepack 0.37.0 |
| **Also included** | npm, Yarn (through Corepack), bash, gcompat, git, ShellCheck 0.12.0 |
| **User** | `node` (uid 1000) with passwordless `doas` (`doas apk add ...`) |
| **Tags** | `latest`, `26.15.0`, `26.15.0-YYYYMMDD` |

## Quick start

Run in an empty directory; the commands work on the files of the current directory, mounted as the home directory of the container. [CI](https://github.com/aljazmc/dockerfiles/actions/workflows/ci.yml) runs these commands to check that they work.

```sh
# open the REPL of Node.js
docker run --rm -it aljazmc/node-alpine

# the versions of Node.js, npm and Corepack
docker run --rm aljazmc/node-alpine sh -c "node --version && npm --version && corepack --version"

# set up a Yarn Berry project in the current directory
docker run --rm -v .:/home/node -w /home/node aljazmc/node-alpine yarn init -2
```

<!-- quickstart check
test -f package.json
test -f yarn.lock
-->

## Usage with Docker Compose

```
## docker-compose.yml file
services:
    node:
        image: aljazmc/node-alpine
        working_dir: /home/node
        volumes:
            - .:/home/node
        environment:
            HOME: /home/node
            NODE_ENV: development
        network_mode: host

## print node version
docker-compose run --rm node node -v

## set yarn version to berry
docker-compose run --rm node yarn set version berry

## initialize a new project
docker-compose run --rm node yarn init

## use shell inside the container to print environment variables
docker-compose run --rm node sh -c "printenv"
```

## Notes

- It has no browser; [aljazmc/chromium-alpine](https://github.com/aljazmc/dockerfiles/tree/main/chromium/alpine) is this image with Chromium.
- Alpine Linux uses musl instead of glibc. `gcompat` lets simple binaries built on glibc distributions (e.g. Debian, Ubuntu, Fedora) run here, but not all of them: prefer Alpine packages or programs built on Alpine. The Node.js that `actions/setup-node` downloads does not run; use the one of the image.

## Tags

- `latest`: the newest build.
- `26.15.0`: the Node version in the image, e.g. `aljazmc/node-alpine:26.15.0`. Use it to stay on a known version.
- `26.15.0-YYYYMMDD`: the same version, built on that date (UTC), e.g. `26.15.0-20261212`. Every build receives its own tag. To obtain exactly the same image again, pin the digest as well (`<tag>@sha256:...`), since a rebuild on the same day overwrites the tag.
- Corepack is pinned with `COREPACK_VERSION` in the Dockerfile (`npm install -g corepack@0.37.0`). Node.js is pinned to 26.15.0 with `NODE_VERSION`.

## License

The Dockerfile, the scripts and this README are part of [aljazmc/dockerfiles](https://github.com/aljazmc/dockerfiles), released under the [MIT License](https://github.com/aljazmc/dockerfiles/blob/main/LICENSE).

The software in the image keeps its own license:

| Software | License | In the image |
|---|---|---|
| [Node.js](https://github.com/nodejs/node/blob/main/LICENSE) | MIT | `/usr/local/LICENSE` |

Every other package keeps its license too: `apk info --license <package>` shows it on Alpine, `/usr/share/doc/<package>/copyright` on Debian.
