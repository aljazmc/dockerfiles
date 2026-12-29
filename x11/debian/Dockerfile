FROM debian:13.8

SHELL ["/bin/bash", "-euxo", "pipefail", "-c"]

ARG DEBIAN_FRONTEND=noninteractive \
    LIBX11_VERSION=1.8.12 \
    USER=x11

ENV LANG=C \
    LC_ALL=C \
    PATH="$PATH:/home/$USER"

RUN <<'EOF'
adminDeps=(
    sudo
)
graphicsDeps=(
    gtk2-engines-pixbuf
    imagemagick
)
libsDeps=(
    libdecor-0-0
    libegl1
    libgl1
    libgl1-mesa-dri
    libglx-mesa0
    libpulse0
    libsndio7.0
    libvorbisfile3
    libvulkan1
    libwayland-client0
    libwayland-cursor0
    libwayland-egl1
    "libx11-6=2:$LIBX11_VERSION-*"
    libxcursor1
    libxi6
    libxinerama1
    libxkbcommon-x11-0
    libxkbcommon0
    libxrandr2
    libxss1
    mesa-vulkan-drivers
)
pythonDeps=(
    python3-pil
    python3-pyvirtualdisplay
)
soundDeps=(
    pipewire-alsa
)
x11Deps=(
    gtk2-engines-murrine
    xauth
    xterm
    xvfb
)
apt-get update
apt-get upgrade -y
apt-get install -y --no-install-recommends "${adminDeps[@]}" "${graphicsDeps[@]}" "${libsDeps[@]}" "${pythonDeps[@]}" "${soundDeps[@]}" "${x11Deps[@]}"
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
