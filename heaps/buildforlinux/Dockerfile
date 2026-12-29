# platforms: linux/amd64
# HashLink's JIT, the hl that runs bytecode, only exists for x86-64; on arm64
# its Makefile skips hl. Docker Desktop on Apple silicon runs this image with
# Rosetta, and the games it builds are for x86-64 anyway

FROM debian:13.8

SHELL ["/bin/bash", "-euxo", "pipefail", "-c"]

ARG DEBIAN_FRONTEND=noninteractive

# HashLink 1.16, the last 1.x: the C code of HL/C from Haxe 4.3 needs its
# hl.h, which HashLink 2 changed
ENV HASHLINK_VERSION="1.16" \
    HEAPS_VERSION="2.1.0" \
    USER=heaps

RUN <<'EOT'
adminDeps=(
    sudo
)
develDeps=(
    g++
    haxe
    make
)
graphicsDeps=(
    imagemagick
)
interpretersDeps=(
    neko
)
libdevelDeps=(
    libglu1-mesa-dev
    libmbedtls-dev
    libopenal-dev
    libpng-dev
    libsdl3-dev
    libsqlite3-dev
    libturbojpeg0-dev
    libuv1-dev
    libvorbis-dev
)
libsDeps=(
    libapr1t64
    libgc1
    libgtk-3-0t64
    libmariadb3
    libmbedcrypto16
    libmbedtls21
    libmbedx509-7
    libneko2
    libpcre2-8-0
    libpulse0
    libsndio7.0
    libsqlite3-0
    zlib1g
)
miscDeps=(
    ca-certificates
)
netDeps=(
    rsync
)
pythonDeps=(
    python3-pil
    python3-pyvirtualdisplay
)
utilsDeps=(
    unzip
    zip
)
vcsDeps=(
    git
)
videoDeps=(
    pipewire-bin
)
webDeps=(
    curl
)
x11Deps=(
    xauth
    xvfb
)
apt-get update
apt-get upgrade -y
apt-get install -y --no-install-recommends "${adminDeps[@]}" "${develDeps[@]}" "${graphicsDeps[@]}" "${interpretersDeps[@]}" "${libdevelDeps[@]}" "${libsDeps[@]}" "${miscDeps[@]}" "${netDeps[@]}" "${pythonDeps[@]}" "${utilsDeps[@]}" "${vcsDeps[@]}" "${videoDeps[@]}" "${webDeps[@]}" "${x11Deps[@]}"
rm -rf /var/lib/apt/lists/*
mkdir -p /usr/src/hashlink
cd /usr/src/hashlink
git clone --depth 1 --branch "$HASHLINK_VERSION" https://github.com/HaxeFoundation/hashlink .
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

COPY --from=koalaman/shellcheck:v0.12.0 /bin/shellcheck /usr/local/bin/
COPY --chmod="+x" bundle.sh docker-entrypoint.sh makesh.sh /usr/local/bin/

USER $USER
WORKDIR /home/$USER

ENTRYPOINT ["docker-entrypoint.sh"]
