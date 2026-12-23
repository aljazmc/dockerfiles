FROM debian:13.8

SHELL ["/bin/bash", "-euxo", "pipefail", "-c"]

ARG DEBIAN_FRONTEND=noninteractive

ENV HASHLINK_MACOS=/usr/local/hashlink-macos \
    HEAPS_VERSION="2.1.0" \
    USER=heaps

RUN <<'EOT'
adminDeps=(
    sudo
)
develDeps=(
    haxe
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
otherosfsDeps=(
    xorriso
)
utilsDeps=(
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
apt-get install -y --no-install-recommends "${adminDeps[@]}" "${develDeps[@]}" "${interpretersDeps[@]}" "${libsDeps[@]}" "${miscDeps[@]}" "${netDeps[@]}" "${otherosfsDeps[@]}" "${utilsDeps[@]}" "${vcsDeps[@]}" "${webDeps[@]}"
rm -rf /var/lib/apt/lists/*
mkdir -p /usr/src/hashlink
cd /usr/src/hashlink
git clone --depth 1 --branch latest https://github.com/HaxeFoundation/hashlink .
HASHLINK_COMMIT="$(git rev-parse --short=7 HEAD)"
rm -rf .git
cd /tmp
curl -fsSLO "https://github.com/HaxeFoundation/hashlink/releases/download/latest/hashlink-${HASHLINK_COMMIT}-darwin-cmake.tar.gz"
tar -xzf "hashlink-${HASHLINK_COMMIT}-darwin-cmake.tar.gz"
mv "hashlink-${HASHLINK_COMMIT}-darwin-cmake" "$HASHLINK_MACOS"
rm "hashlink-${HASHLINK_COMMIT}-darwin-cmake.tar.gz"
EOT

RUN <<EOT
groupadd --gid 1000 "$USER"
useradd --uid 1000 --gid "$USER" --shell /bin/bash --create-home "$USER"
echo "$USER:$USER" | chpasswd
echo "${USER} ALL=(ALL) NOPASSWD:ALL" > "/etc/sudoers.d/90-$USER"
EOT

COPY --from=koalaman/shellcheck:v0.12.0 /bin/shellcheck /usr/local/bin/
COPY --chmod="+x" bundle.sh docker-entrypoint.sh makedmg.sh /usr/local/bin/

USER $USER
WORKDIR /home/$USER

ENTRYPOINT ["docker-entrypoint.sh"]
