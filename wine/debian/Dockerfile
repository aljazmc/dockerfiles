FROM debian:13.8

SHELL ["/bin/bash", "-euxo", "pipefail", "-c"]

ARG DEBIAN_FRONTEND=noninteractive \
    USER=wine \
    WINE_VERSION=11.23

ENV PATH="$PATH:/home/$USER"

RUN <<'EOF'
runtimeDeps=(
    ca-certificates
    imagemagick
    sudo
    xauth
    xvfb
)
buildDeps=(
    gpg
    wget
)
libraries=(
    libdbus-1-3
    libegl1
    libfontconfig1
    libfreetype6
    libgl1
    libgl1-mesa-dri
    libglx-mesa0
    libgnutls30t64
    libsdl2-2.0-0
    libvulkan1
    libxcomposite1
    libxcursor1
    libxfixes3
    libxi6
    libxinerama1
    libxrandr2
    libxrender1
    libxxf86vm1
    mesa-vulkan-drivers
    libdbus-1-3:i386
    libegl1:i386
    libfontconfig1:i386
    libfreetype6:i386
    libgl1-mesa-dri:i386
    libgl1:i386
    libglx-mesa0:i386
    libgnutls30t64:i386
    libsdl2-2.0-0:i386
    libvulkan1:i386
    libxcomposite1:i386
    libxcursor1:i386
    libxfixes3:i386
    libxi6:i386
    libxinerama1:i386
    libxrandr2:i386
    libxrender1:i386
    libxxf86vm1:i386
    mesa-vulkan-drivers:i386
)
wine=(
    "winehq-devel=$WINE_VERSION~*"
    "wine-devel=$WINE_VERSION~*"
    "wine-devel-i386:i386=$WINE_VERSION~*"
)
# on arm64 only the i386 packages can be installed
if [ "$(dpkg --print-architecture)" = amd64 ]; then
    wine+=("wine-devel-amd64=$WINE_VERSION~*")
fi
apt-get update
apt-get upgrade -y
apt-get install -y --no-install-recommends "${runtimeDeps[@]}" "${buildDeps[@]}"

dpkg --add-architecture i386
wget -NP /etc/apt/sources.list.d/ https://dl.winehq.org/wine-builds/debian/dists/trixie/winehq-trixie.sources

install -d -m 755 /etc/apt/keyrings
wget -O - https://dl.winehq.org/wine-builds/winehq.key | gpg --dearmor -o /etc/apt/keyrings/winehq-archive.key -

apt-get update
apt-get install -y --no-install-recommends "${libraries[@]}" "${wine[@]}"
apt-get purge -y --auto-remove "${buildDeps[@]}"
apt-get dist-clean

groupadd --gid 1000 "$USER"
useradd --uid 1000 --gid "$USER" --shell /bin/bash --create-home "$USER"
echo "$USER:$USER" | chpasswd
echo "${USER} ALL=(ALL) NOPASSWD:ALL" > "/etc/sudoers.d/90-$USER"
EOF

USER $USER
WORKDIR /home/$USER

COPY --from=koalaman/shellcheck:v0.12.0 /bin/shellcheck /usr/local/bin/
COPY --chmod="+x" docker-entrypoint.sh /usr/local/bin/
ENTRYPOINT ["docker-entrypoint.sh"]

CMD [ "bash" ]
