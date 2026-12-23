FROM debian:13.8

SHELL ["/bin/bash", "-euxo", "pipefail", "-c"]

ARG DEBIAN_FRONTEND=noninteractive

# HashLink 1.16, the last 1.x: the C code of HL/C from Haxe 4.3 needs its
# hl.h, which HashLink 2 changed
ENV HASHLINK_VERSION="1.16" \
    HASHLINK_WIN64=/usr/local/hashlink-win64 \
    HEAPS_VERSION="2.1.0" \
    USER=heaps

RUN <<'EOT'
adminDeps=(
    sudo
)
develDeps=(
    gcc-mingw-w64-x86-64
    haxe
    nsis
)
interpretersDeps=(
    neko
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
utilsDeps=(
    unzip
    zip
)
vcsDeps=(
    git
)
webDeps=(
    curl
)
apt-get update
apt-get upgrade -y
apt-get install -y --no-install-recommends "${adminDeps[@]}" "${develDeps[@]}" "${interpretersDeps[@]}" "${libsDeps[@]}" "${miscDeps[@]}" "${netDeps[@]}" "${utilsDeps[@]}" "${vcsDeps[@]}" "${webDeps[@]}"
rm -rf /var/lib/apt/lists/*
mkdir -p /usr/src/hashlink
cd /usr/src/hashlink
git clone --depth 1 --branch "$HASHLINK_VERSION" https://github.com/HaxeFoundation/hashlink .
rm -rf .git
cd /tmp
curl -fsSLO "https://github.com/HaxeFoundation/hashlink/releases/download/${HASHLINK_VERSION}/hashlink-${HASHLINK_VERSION}.0-win.zip"
unzip -q "hashlink-${HASHLINK_VERSION}.0-win.zip"
mv "hashlink-${HASHLINK_VERSION}.0-win" "$HASHLINK_WIN64"
rm "hashlink-${HASHLINK_VERSION}.0-win.zip"
EOT

RUN <<EOT
groupadd --gid 1000 "$USER"
useradd --uid 1000 --gid "$USER" --shell /bin/bash --create-home "$USER"
echo "$USER:$USER" | chpasswd
echo "${USER} ALL=(ALL) NOPASSWD:ALL" > "/etc/sudoers.d/90-$USER"
EOT

COPY --from=koalaman/shellcheck:v0.12.0 /bin/shellcheck /usr/local/bin/
COPY --chmod="+x" bundle.sh docker-entrypoint.sh makeexe.sh /usr/local/bin/

USER $USER
WORKDIR /home/$USER

ENTRYPOINT ["docker-entrypoint.sh"]
