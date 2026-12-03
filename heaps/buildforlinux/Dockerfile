# platforms: linux/amd64
# HashLink's JIT, the hl that runs bytecode, only exists for x86-64; on arm64
# its Makefile skips hl. Docker Desktop on Apple silicon runs this image with
# Rosetta, and the games it builds are for x86-64 anyway

FROM debian:13.8

SHELL ["/bin/bash", "-euxo", "pipefail", "-c"]

ARG DEBIAN_FRONTEND=noninteractive

ENV HEAPS_VERSION="2.1.0" \
    USER=heaps

RUN <<'EOT'
commonDeps=(
    ca-certificates
    git
    haxe
    libapr1t64
    libgc1
    libgtk-3-0t64
    libmariadb3
    libmbedcrypto16
    libmbedtls21
    libmbedx509-7
    libneko2
    libpcre2-8-0
    libsqlite3-0
    neko
    rsync
    shellcheck
    sudo
    zlib1g
)
linuxDeps=(
    g++
    libglu1-mesa-dev
    libmbedtls-dev
    libopenal-dev
    libpng-dev
    libpulse0
    libsdl3-dev
    libsndio7.0
    libsqlite3-dev
    libturbojpeg0-dev
    libuv1-dev
    libvorbis-dev
    make
    pipewire-bin
)
apt-get update
apt-get upgrade -y
apt-get install -y --no-install-recommends "${commonDeps[@]}" "${linuxDeps[@]}"
rm -rf /var/lib/apt/lists/*
mkdir -p /usr/src/hashlink
cd /usr/src/hashlink
git clone --depth 1 --branch latest https://github.com/HaxeFoundation/hashlink .
make
make install
ldconfig
# fail here rather than publish an image without the runtime
command -v hl
make clean
rm -rf .git
EOT

RUN <<EOT
groupadd --gid 1000 "$USER"
useradd --uid 1000 --gid "$USER" --shell /bin/bash --create-home "$USER"
echo "$USER:$USER" | chpasswd
echo "${USER} ALL=(ALL) NOPASSWD:ALL" > "/etc/sudoers.d/90-$USER"
EOT

COPY --chmod="+x" bundle docker-entrypoint.sh makesh /usr/local/bin/

USER $USER
WORKDIR /home/$USER

ENTRYPOINT ["docker-entrypoint.sh"]
