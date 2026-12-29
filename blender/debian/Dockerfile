FROM debian:13.8

SHELL ["/bin/bash", "-euxo", "pipefail", "-c"]

ARG BLENDER_VERSION=5.2 \
    DEBIAN_FRONTEND=noninteractive \
    DRACO_VERSION=2.2.0 \
    RUFF_VERSION=0.17.7 \
    USER=blender

ENV LANG=C \
    LC_ALL=C \
    PATH="$PATH:/home/$USER:/home/$USER/.local/bin"

COPY forky.sources /etc/apt/sources.list.d/

RUN <<'EOF'
adminDeps=(
    sudo
)
graphicsDeps=(
    "blender=$BLENDER_VERSION*"
    imagemagick
)
libsDeps=(
    libegl1
    libgbm1
    libgl1-mesa-dri
    libheif-plugin-aomenc
    libmagickcore-7.q16-10-extra
    libopengl0
)
miscDeps=(
    ca-certificates
)
pythonDeps=(
    python3-all
    python3-cattr
    python3-numpy
    python3-pil
    python3-pip
    python3-pytest
    python3-pyvirtualdisplay
    python3-requests
)
textDeps=(
    libxml2-utils
)
utilsDeps=(
    unzip
    zip
)
videoDeps=(
    ffmpeg
)
webDeps=(
    curl
)
x11Deps=(
    xauth
    xvfb
)
apt-get update
apt-get full-upgrade -y
apt-get install -y --no-install-recommends "${adminDeps[@]}" "${graphicsDeps[@]}" "${libsDeps[@]}" "${miscDeps[@]}" "${pythonDeps[@]}" "${textDeps[@]}" "${utilsDeps[@]}" "${videoDeps[@]}" "${webDeps[@]}" "${x11Deps[@]}"
python3 -m pip install --no-cache-dir --root-user-action=ignore --break-system-packages --disable-pip-version-check "ruff==$RUFF_VERSION"
python3 -m pip install --no-cache-dir --root-user-action=ignore --break-system-packages --disable-pip-version-check --target=/usr/share/blender/scripts/modules "DracoPy==$DRACO_VERSION"

apt-get autoremove -y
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
