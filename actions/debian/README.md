# aljazmc/actions-debian

A Debian image for running GitHub Actions workflows locally with [act](https://github.com/nektos/act), or as a CI job container: Node.js, Corepack, the Docker CLI, git, FFmpeg, ShellCheck, Ruff, and Firefox ESR with Xvfb and ImageMagick for headless browser testing.

[![Docker pulls](https://img.shields.io/docker/pulls/aljazmc/actions-debian?logo=docker&logoColor=white)](https://hub.docker.com/r/aljazmc/actions-debian)
[![Image size](https://img.shields.io/docker/image-size/aljazmc/actions-debian/latest?logo=docker&logoColor=white)](https://hub.docker.com/r/aljazmc/actions-debian/tags)
[![Version](https://img.shields.io/docker/v/aljazmc/actions-debian?sort=semver&logo=docker&logoColor=white)](https://hub.docker.com/r/aljazmc/actions-debian/tags)
[![platforms: amd64 | arm64](https://img.shields.io/badge/platforms-amd64%20%7C%20arm64-2496ed?logo=docker&logoColor=white)](https://github.com/aljazmc/dockerfiles#building-and-testing)
[![Debian: 13.8](https://img.shields.io/badge/Debian-13.8-a81d33?logo=debian&logoColor=white)](https://hub.docker.com/_/debian)
[![Node.js: 26.15.0](https://img.shields.io/badge/Node.js-26.15.0-5fa04e?logo=nodedotjs&logoColor=white)](https://github.com/nodejs/node/blob/main/LICENSE)
[![Node.js license: MIT](https://img.shields.io/badge/Node.js%20license-MIT-blue)](#license)
[![CI](https://github.com/aljazmc/dockerfiles/actions/workflows/ci.yml/badge.svg)](https://github.com/aljazmc/dockerfiles/actions/workflows/ci.yml)
[![passwordless sudo: development only](https://img.shields.io/badge/passwordless%20sudo-development%20only-e05d44)](#intended-use)
[![Dockerfile license: MIT](https://img.shields.io/badge/Dockerfile%20license-MIT-blue)](https://github.com/aljazmc/dockerfiles/blob/main/LICENSE)

[Docker Hub](https://hub.docker.com/r/aljazmc/actions-debian) · [Source](https://github.com/aljazmc/dockerfiles/tree/main/actions/debian) · [All images](https://github.com/aljazmc/dockerfiles)

## Intended use

> **Notice:** This image is intended for development, testing and continuous integration only. Its default user, `actions`, may run any command as root through `sudo` without a password, so the user account inside the container does not limit what a process can do. The image is not intended for production use: do not use it to run services that are reachable from untrusted networks, and do not rely on the container user as a security boundary.

## Overview

| | |
|---|---|
| **Base image** | `debian:13.8` |
| **Software** | Node.js 26.15.0 (official build, GPG verified) with Corepack 0.37.0 |
| **Also included** | npm, Yarn (through Corepack), git, Docker CE CLI with buildx and compose, FFmpeg, Python 3 with NumPy, mido, rtmidi and pytest, ShellCheck 0.12.0, Ruff 0.17.7 (pip), PHP 8.4 with Composer 2.11.4, PHPUnit 13.5.4, PHP_CodeSniffer 3.13.6 with the WordPress standards 3.4.1, PHP CS Fixer 3.95.33 and PHPStan 2.4.0, Firefox ESR (headless, or on a virtual display with Xvfb and `xvfb-run`), Pillow (`ImageGrab`: screenshots from Python), PyVirtualDisplay, ImageMagick |
| **User** | `actions` (uid 1000) with passwordless `sudo` (`sudo apt-get install ...`) |
| **Tags** | `latest`, `13.8`, `13.8-YYYYMMDD` (the Debian version) |

## Quick start

Run in an empty directory; the commands work on the files of the current directory, mounted as the home directory of the container. [CI](https://github.com/aljazmc/dockerfiles/actions/workflows/ci.yml) runs these commands to check that they work.

<!-- quickstart setup
printf '#!/bin/sh\necho "hello $1"\n' > hello.sh
printf 'print("hello")\n' > hello.py
mkdir src tests
printf '<?php\n\nnamespace App;\n\nfinal class Hello\n{\n    public function __toString(): string\n    {\n        return "hello";\n    }\n}\n' > src/Hello.php
printf '<?php\nrequire __DIR__ . "/../src/Hello.php";\nfinal class HelloTest extends PHPUnit\Framework\TestCase {\npublic function testHello(): void { $this->assertSame("hello", (string) new App\Hello()); } }\n' > tests/HelloTest.php
-->

```sh
# open a shell, with the current directory as the home directory
docker run --rm -it -v .:/home/actions -w /home/actions aljazmc/actions-debian

# the tools a CI job gets
docker run --rm aljazmc/actions-debian sh -c "node --version && corepack --version && git --version && docker --version && ruff version"

# lint the shell scripts and the Python code of the current directory
docker run --rm -v .:/home/actions -w /home/actions aljazmc/actions-debian sh -c "shellcheck *.sh && ruff check --no-cache ."

# check the PHP code of the current directory, and test it
docker run --rm -v .:/home/actions -w /home/actions aljazmc/actions-debian sh -c "phpcs --standard=PSR12 src && phpstan analyse --no-progress --level=max src && phpunit tests"
```

## Usage with Docker Compose

```
## docker-compose.yml file
services:
    node:
        image: aljazmc/actions-debian
        working_dir: /home/actions
        volumes:
            - .:/home/actions
        environment:
            HOME: /home/actions
            NODE_ENV: development
        network_mode: host

## print corepack version
docker-compose run --rm node corepack -v

## set yarn version to berry
docker-compose run --rm node yarn set version berry

## initialize a new project
docker-compose run --rm node yarn init

## use shell inside the container to print environment variables
docker-compose run --rm node sh -c "printenv"
```

## Notes

- The PHP tools are for projects without their own. `composer install` gives a project the versions of its `composer.lock` in `vendor/bin`, with their standards and plug-ins; run those there.
- PHP has the extensions bcmath, ctype, curl, dom, exif, fileinfo, gd, iconv, intl, mbstring, mysqli, openssl, pcntl, pdo_mysql, pdo_sqlite, posix, simplexml, sodium, sqlite3, tokenizer, xml, xmlreader, xmlwriter and zip, pcov for the coverage of PHPUnit, and no memory limit. Others are packages: `sudo apt-get install php8.4-*`.
- PHP_CodeSniffer is a 3.x, which the WordPress standards need; 4.x is a project's `composer require` away.

## Tags

- `latest`: the newest build.
- `13.8`: the Debian Linux version in the image, e.g. `aljazmc/actions-debian:13.8`. Use it to stay on a known version.
- `13.8-YYYYMMDD`: the same version, built on that date (UTC), e.g. `13.8-20261127`. Every build receives its own tag. To obtain exactly the same image again, pin the digest as well (`<tag>@sha256:...`), since a rebuild on the same day overwrites the tag.
- Corepack is pinned with `COREPACK_VERSION` in the Dockerfile (`npm install -g corepack@0.37.0`). Node.js is pinned to 26.15.0 with `NODE_VERSION`.
- PHP is the distribution's package of the 8.4 series. Composer (sha256 checked) and the PHP tools are pinned with `COMPOSER_VERSION`, `PHPUNIT_VERSION`, `PHPCS_VERSION`, `WPCS_VERSION`, `PHP_CS_FIXER_VERSION` and `PHPSTAN_VERSION`; Composer refuses versions with known vulnerabilities, so the build fails when one of them has to be raised.

## License

The Dockerfile, the scripts and this README are part of [aljazmc/dockerfiles](https://github.com/aljazmc/dockerfiles), released under the [MIT License](https://github.com/aljazmc/dockerfiles/blob/main/LICENSE).

The software in the image keeps its own license:

| Software | License | In the image |
|---|---|---|
| [Node.js](https://github.com/nodejs/node/blob/main/LICENSE) | MIT | `/usr/local/LICENSE` |
| [PHP](https://www.php.net/license/) | PHP-3.01 | `/usr/share/doc/php8.4-cli/copyright` |
| [Composer](https://github.com/composer/composer/blob/main/LICENSE), [PHP CS Fixer](https://github.com/PHP-CS-Fixer/PHP-CS-Fixer/blob/master/LICENSE), [PHPStan](https://github.com/phpstan/phpstan/blob/HEAD/LICENSE), [WordPress standards](https://github.com/WordPress/WordPress-Coding-Standards/blob/develop/LICENSE) | MIT | `/opt/php/*/vendor` |
| [PHPUnit](https://github.com/sebastianbergmann/phpunit/blob/main/LICENSE), [PHP_CodeSniffer](https://github.com/PHPCSStandards/PHP_CodeSniffer/blob/master/licence.txt) | BSD-3-Clause | `/opt/php/*/vendor` |
