# aljazmc/heaps-buildforlinux

Haxe, Neko, HashLink and the Heaps game engine, for compiling Heaps games and bundling them with their libraries for GNU/Linux.

[![Docker pulls](https://img.shields.io/docker/pulls/aljazmc/heaps-buildforlinux?logo=docker&logoColor=white)](https://hub.docker.com/r/aljazmc/heaps-buildforlinux)
[![Image size](https://img.shields.io/docker/image-size/aljazmc/heaps-buildforlinux/latest?logo=docker&logoColor=white)](https://hub.docker.com/r/aljazmc/heaps-buildforlinux/tags)
[![Version](https://img.shields.io/docker/v/aljazmc/heaps-buildforlinux?sort=semver&logo=docker&logoColor=white)](https://hub.docker.com/r/aljazmc/heaps-buildforlinux/tags)
[![platforms: amd64](https://img.shields.io/badge/platforms-amd64-2496ed?logo=docker&logoColor=white)](https://github.com/aljazmc/dockerfiles#building-and-testing)
[![Debian: 13.8](https://img.shields.io/badge/Debian-13.8-a81d33?logo=debian&logoColor=white)](https://hub.docker.com/_/debian)
[![Heaps: 2.1.0](https://img.shields.io/badge/Heaps-2.1.0-f68712?logo=haxe&logoColor=white)](https://github.com/HeapsIO/heaps/blob/master/LICENSE)
[![Heaps license: MIT](https://img.shields.io/badge/Heaps%20license-MIT-blue)](#license)
[![CI](https://github.com/aljazmc/dockerfiles/actions/workflows/ci.yml/badge.svg)](https://github.com/aljazmc/dockerfiles/actions/workflows/ci.yml)
[![passwordless sudo: development only](https://img.shields.io/badge/passwordless%20sudo-development%20only-e05d44)](#intended-use)
[![Dockerfile license: MIT](https://img.shields.io/badge/Dockerfile%20license-MIT-blue)](https://github.com/aljazmc/dockerfiles/blob/main/LICENSE)

[Docker Hub](https://hub.docker.com/r/aljazmc/heaps-buildforlinux) · [Source](https://github.com/aljazmc/dockerfiles/tree/main/heaps/buildforlinux) · [All images](https://github.com/aljazmc/dockerfiles)

## Intended use

> **Notice:** This image is intended for development, testing and continuous integration only. Its default user, `heaps`, may run any command as root through `sudo` without a password, so the user account inside the container does not limit what a process can do. The image is not intended for production use: do not use it to run services that are reachable from untrusted networks, and do not rely on the container user as a security boundary.

## Overview

| | |
|---|---|
| **Base image** | `debian:13.8` |
| **Software** | Heaps 2.1.0 (installed from haxelib on the first start) |
| **Also included** | Haxe, Neko, HashLink 1.16 (built from source), g++, SDL3, OpenAL, `bundle.sh` and `makesh.sh`, curl, zip and unzip for haxelib libraries, Xvfb (`xvfb-run`), ImageMagick (`import -window root shot.png`: screenshots of the virtual display), ShellCheck 0.12.0 |
| **User** | `heaps` (uid 1000) with passwordless `sudo` (`sudo apt-get install ...`) |
| **Tags** | `latest`, `2.1.0`, `2.1.0-YYYYMMDD` |

## Apple silicon and other arm64 machines

The image is for `linux/amd64` only. HashLink's JIT, the `hl` that runs the bytecode, exists for x86-64 only, so HashLink's build leaves it out on arm64, and the games the image builds are for x86-64 anyway. On a Mac with Apple silicon, Docker Desktop runs the image with Rosetta; the commands below pass `--platform linux/amd64` so that Docker picks it there, rather than an older `arm64` image without `hl`, which stops with `hl: command not found`.

## Quick start

Run in an empty directory; the commands work on the files of the current directory, mounted as the home directory of the container. [CI](https://github.com/aljazmc/dockerfiles/actions/workflows/ci.yml) runs these commands to check that they work.

<!-- quickstart setup
mkdir -p src
cat > compile.hxml <<'EOF'
-cp src
-lib format
-lib heaps
-lib hlsdl
-hl hello.hl
-main Main
EOF
cat > src/Main.hx <<'EOF'
class Main extends hxd.App {
    override function init() {
        new h2d.Text(hxd.res.DefaultFont.get(), s2d).text = "Hello Heaps!";
    }
    static function main() {
        new Main();
    }
}
EOF
-->

```sh
# the first start installs Heaps and its libraries with haxelib, into ~/haxelib
docker run --rm --platform linux/amd64 -v .:/home/heaps -w /home/heaps aljazmc/heaps-buildforlinux "haxe --version && haxelib list heaps"

# compile the project of the current directory to hello.hl
docker run --rm --platform linux/amd64 -v .:/home/heaps -w /home/heaps aljazmc/heaps-buildforlinux "haxe compile.hxml"

# bundle it with HashLink and its libraries: dist/hello and dist/hello.tar.gz
docker run --rm --platform linux/amd64 -v .:/home/heaps -w /home/heaps aljazmc/heaps-buildforlinux "bundle.sh hello.hl"
```

<!-- quickstart check
test -x dist/hello/hello
test -s dist/hello.tar.gz
-->

## GPU access

The container user needs the host's `render`, `video` and `audio` groups to use the GPU and the sound card. Without them the game falls back to software rendering. The group ids differ between distributions, so look them up with `stat -c %g /dev/dri/renderD128 /dev/dri/card0 /dev/snd/controlC0`.

## Usage with Docker Compose

```
## docker-compose.yml example for GNU/Linux host
services:
    heaps:
        image: aljazmc/heaps-buildforlinux
        platform: linux/amd64
        working_dir: /home/heaps
        user: heaps
        environment:
            DISPLAY: $DISPLAY
            XDG_RUNTIME_DIR: /run/user/1000
        volumes:
            - .:/home/heaps
            - /home/$USER/.Xauthority:/home/heaps/.Xauthority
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
        network_mode: host

## the first start installs Heaps and its libraries with haxelib
docker compose run --rm heaps

## run commands in the container:
docker compose run --rm heaps "haxe compile.hxml && hl hello.hl"
```

## How to bundle the game with its libraries

The commands expect a Heaps project in the current directory with a `compile.hxml` that compiles it to `hello.hl`, like this one, and the sources in `src`:

```hxml
-cp src
-lib format
-lib heaps
-lib hlsdl
-hl hello.hl
-main Main
```

A compiled `.hl` file needs the HashLink runtime (`hl`, `libhl.so`, `*.hdll`) and the libraries the `.hdll` files depend on (SDL3, OpenAL, libpng, libturbojpeg, libvorbis, libuv, ...). To run the game on a machine without Haxe and HashLink installed, copy all of them next to the `.hl` file together with a small launcher script.

```
## the image contains this script as the `bundle.sh` command ([source](https://github.com/aljazmc/dockerfiles/blob/main/heaps/buildforlinux/bundle.sh)):
#!/bin/bash
set -e

# a .hl file of bytecode, run by hl, or an executable of HL/C
INPUT="${1:-hello.hl}"
NAME="$(basename "${INPUT%.hl}")"
DIST="dist/$NAME"
HDLLS=(fmt heaps openal sdl ui uv)
BUNDLE_LIBS="libSDL3|libopenal|libpng16|libturbojpeg|libvorbis|libogg|libuv|libsndio|libdecor|libmbed|libsqlite3"

rm -rf "$DIST"
mkdir -p "$DIST"

case "$INPUT" in
    *.hl)
        cp "$INPUT" "$(command -v hl)" "$DIST"/
        RUN="./hl $NAME.hl"
        ;;
    *)
        [ -x "$INPUT" ] || { echo "ERROR: expected a .hl file or an executable"; exit 1; }
        cp "$INPUT" "$DIST/$NAME.bin"
        RUN="./$NAME.bin"
        ;;
esac
cp /usr/local/lib/libhl.so "$DIST"/
for HDLL in "${HDLLS[@]}"; do
    cp /usr/local/lib/"$HDLL".hdll "$DIST"/
done
if [ -d res ]; then
    cp -r res "$DIST"/
fi

ldd "$DIST"/*.hdll "$DIST"/libhl.so \
    | awk '/=> \// {print $3}' \
    | grep -E "/($BUNDLE_LIBS)[^/]*$" \
    | sort -u \
    | xargs -r cp -L -t "$DIST"/

cat <<EOF > "$DIST/$NAME"
#!/bin/sh
cd "\$(dirname "\$0")"
export LD_LIBRARY_PATH="\$PWD\${LD_LIBRARY_PATH:+:\$LD_LIBRARY_PATH}"
exec $RUN "\$@"
EOF
chmod +x "$DIST/$NAME"

tar -czf "dist/$NAME.tar.gz" -C dist "$NAME"

## option 1: bundle HashLink bytecode, run by hl
docker compose run --rm heaps "haxe compile.hxml && bundle.sh hello.hl"

## option 2: bundle a native executable (HL/C, compiled with gcc)

## Save this as `compile-hlc.hxml`:
-cp src
-lib format
-lib heaps
-lib hlsdl
-hl out/main.c
-main Main

## Compile the generated C code to `hello` and bundle it:
docker compose run --rm heaps '
haxe compile-hlc.hxml &&
gcc -O2 -std=c11 -I out out/main.c -o hello \
    -lhl -L/usr/local/lib -l:fmt.hdll -l:heaps.hdll -l:openal.hdll -l:sdl.hdll -l:ui.hdll -l:uv.hdll \
    -luv -lm &&
bundle.sh hello
'

## both options make the `dist/hello` directory and the `dist/hello.tar.gz` archive. To run the game, extract the archive on the target machine and start the launcher:
tar -xzf hello.tar.gz
./hello/hello
```

### Notes
- `bundle.sh` takes a `.hl` file, which the launcher runs with `hl`, or an executable of HL/C, which it runs as `<name>.bin`. HL/C needs HashLink 1, which is why the image has HashLink 1.16, the last 1.x release: the C code Haxe 4.3 makes does not compile with the `hl.h` of HashLink 2.
- `HDLLS` lists the HashLink libraries that are copied. Add `ssl`, `sqlite` or `mysql` if the project uses them. Their dependencies are picked up automatically. To change the lists, copy the command into the project (`cp /usr/local/bin/bundle.sh .`), edit it and run `./bundle.sh` instead.
- `BUNDLE_LIBS` lists the libraries that are copied from the image. Everything else, such as glibc, X11, Wayland, GPU drivers, ALSA, PulseAudio and PipeWire, is expected on the target machine.
- If the project loads resources from the `res` directory at runtime (`hxd.Res.initLocal()`), the directory is copied too. With `hxd.Res.initEmbed()` the resources are already inside the `.hl` file.
- The libraries come from Debian 13 (trixie), so the target machine needs glibc 2.38 or newer (e.g. Ubuntu 24.04, Debian 13, Fedora 39 or newer; not Debian 12 or Ubuntu 22.04) and an X11 or Wayland desktop. `objdump -T dist/hello/* | grep -o 'GLIBC_[0-9.]*' | sort -uV | tail -n1` shows the version a bundle needs.
- The launcher sets `LD_LIBRARY_PATH` to its own directory, so the bundled libraries are used instead of the system ones.

## How to make a self-extracting .sh archive

The `.sh` file is a small shell script with the game appended as a `.tar.gz` archive. When it starts, it extracts the game to a temporary directory, runs it with the same arguments, returns its exit code and deletes the directory when the game exits. It only needs `sh`, `tar`, `gzip` and `mktemp`, which every GNU/Linux distribution has.

```
## the image contains this script as the `makesh.sh` command ([source](https://github.com/aljazmc/dockerfiles/blob/main/heaps/buildforlinux/makesh.sh)):
#!/bin/bash
set -e

DIR="${1:?usage: makesh.sh <directory> <executable in the directory> <output.sh>}"
RUN="${2:?usage: makesh.sh <directory> <executable in the directory> <output.sh>}"
OUT="${3:?usage: makesh.sh <directory> <executable in the directory> <output.sh>}"

cat <<EOF > "$OUT"
#!/bin/sh
set -e
TMP="\$(mktemp -d)"
trap 'rm -rf "\$TMP"' EXIT
trap 'exit 130' INT TERM HUP
ARCHIVE="\$(awk '/^__ARCHIVE__\$/ { print NR + 1; exit }' "\$0")"
tail -n +"\$ARCHIVE" "\$0" | tar -xz -C "\$TMP"
"\$TMP/$RUN" "\$@"
exit \$?
__ARCHIVE__
EOF
tar -czf - -C "$DIR" . >> "$OUT"
chmod +x "$OUT"

## create the archive:
docker compose run --rm heaps "haxe compile.hxml && bundle.sh hello.hl && makesh.sh dist/hello hello dist/hello.sh"
```

The result is `dist/hello.sh`. Copy it to the target machine and start it with `./hello.sh`.

### Notes
- Usage: `makesh.sh <directory> <executable in the directory> <output.sh>`. The whole directory is packed and the executable is started from inside it.
- The game is extracted on every start. If `/tmp` is mounted with `noexec`, point `TMPDIR` to another directory: `TMPDIR=~/.cache ./hello.sh`.
- The requirements of the bundle (glibc 2.38 or newer, X11 or Wayland desktop) apply to the `.sh` archive too.
- The game runs from a temporary directory that is removed when it exits, so write files that should persist, like saved games, to the user's data directory (`$XDG_DATA_HOME`, by default `~/.local/share`). `hxd.Save` writes to the working directory by default.

## Tags

- `latest`: the newest build.
- `2.1.0`: the Heaps version in the image, e.g. `aljazmc/heaps-buildforlinux:2.1.0`. Use it to stay on a known version.
- `2.1.0-YYYYMMDD`: the same version, built on that date (UTC), e.g. `2.1.0-20261122`. Every build receives its own tag. To obtain exactly the same image again, pin the digest as well (`<tag>@sha256:...`), since a rebuild on the same day overwrites the tag.
- Heaps is installed from haxelib on the first start of the container (into `~/haxelib`), pinned with the `HEAPS_VERSION` environment variable set in the Dockerfile. An existing `~/haxelib` directory is kept as it is.

## License

The Dockerfile, the scripts and this README are part of [aljazmc/dockerfiles](https://github.com/aljazmc/dockerfiles), released under the [MIT License](https://github.com/aljazmc/dockerfiles/blob/main/LICENSE).

The software in the image keeps its own license:

| Software | License | In the image |
|---|---|---|
| [Heaps](https://github.com/HeapsIO/heaps/blob/master/LICENSE) | MIT | `~/haxelib/heaps/*/LICENSE` after the first start |

Every other package keeps its license too: `apk info --license <package>` shows it on Alpine, `/usr/share/doc/<package>/copyright` on Debian.
