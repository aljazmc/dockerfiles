FROM debian:13.8

SHELL ["/bin/bash", "-euxo", "pipefail", "-c"]

ARG DEBIAN_FRONTEND=noninteractive \
    USER=wine \
    WINE_VERSION=11.23

ENV PATH="$PATH:/home/$USER"

RUN <<'EOF'
adminDeps=(
    sudo
)
graphicsDeps=(
    imagemagick
)
libsDeps=(
    libdbus-1-3
    libdbus-1-3:i386
    libegl1
    libegl1:i386
    libfontconfig1
    libfontconfig1:i386
    libfreetype6
    libfreetype6:i386
    libgl1
    libgl1-mesa-dri
    libgl1-mesa-dri:i386
    libgl1:i386
    libglx-mesa0
    libglx-mesa0:i386
    libgnutls30t64
    libgnutls30t64:i386
    libsdl2-2.0-0
    libsdl2-2.0-0:i386
    libvulkan1
    libvulkan1:i386
    libxcomposite1
    libxcomposite1:i386
    libxcursor1
    libxcursor1:i386
    libxfixes3
    libxfixes3:i386
    libxi6
    libxi6:i386
    libxinerama1
    libxinerama1:i386
    libxrandr2
    libxrandr2:i386
    libxrender1
    libxrender1:i386
    libxxf86vm1
    libxxf86vm1:i386
    mesa-vulkan-drivers
    mesa-vulkan-drivers:i386
)
miscDeps=(
    ca-certificates
)
otherosfsDeps=(
    "wine-devel-i386:i386=$WINE_VERSION~*"
    "wine-devel=$WINE_VERSION~*"
    "winehq-devel=$WINE_VERSION~*"
)
pythonDeps=(
    python3-pil
    python3-pyvirtualdisplay
)
utilsDeps=(
    gpg
)
webDeps=(
    wget
)
x11Deps=(
    xauth
    xvfb
)
# on arm64 only the i386 packages can be installed
if [ "$(dpkg --print-architecture)" = amd64 ]; then
    otherosfsDeps+=("wine-devel-amd64=$WINE_VERSION~*")
fi
apt-get update
apt-get upgrade -y
apt-get install -y --no-install-recommends "${adminDeps[@]}" "${graphicsDeps[@]}" "${miscDeps[@]}" "${pythonDeps[@]}" "${utilsDeps[@]}" "${webDeps[@]}" "${x11Deps[@]}"

dpkg --add-architecture i386
wget -NP /etc/apt/sources.list.d/ https://dl.winehq.org/wine-builds/debian/dists/trixie/winehq-trixie.sources

install -d -m 755 /etc/apt/keyrings
wget -O - https://dl.winehq.org/wine-builds/winehq.key | gpg --dearmor -o /etc/apt/keyrings/winehq-archive.key -

apt-get update
apt-get install -y --no-install-recommends "${libsDeps[@]}" "${otherosfsDeps[@]}"
apt-get purge -y --auto-remove "${utilsDeps[@]}" "${webDeps[@]}"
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
