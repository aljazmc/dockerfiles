FROM debian:13.8

SHELL ["/bin/bash", "-euxo", "pipefail", "-c"]

ARG DEBIAN_FRONTEND=noninteractive \
    GIMP_VERSION=3.0.4 \
    RUFF_VERSION=0.17.7 \
    USER=gimp

ENV GIMP=gimp-console \
    LANG=C \
    LC_ALL=C \
    PATH="$PATH:/home/$USER"

RUN <<'EOF'
adminDeps=(
    sudo
)
fontsDeps=(
    fonts-dejavu-core
)
graphicsDeps=(
    "gimp=$GIMP_VERSION-*"
    imagemagick
)
libsDeps=(
    libheif-plugin-aomenc
    libheif-plugin-x265
)
pythonDeps=(
    python3
    python3-gi
    python3-pil
    python3-pip
    python3-pytest
    python3-pyvirtualdisplay
    python3-venv
)
textDeps=(
    ghostscript
)
x11Deps=(
    xauth
    xvfb
)
apt-get update
apt-get upgrade -y
apt-get install -y --no-install-recommends "${adminDeps[@]}" "${fontsDeps[@]}" "${graphicsDeps[@]}" "${libsDeps[@]}" "${pythonDeps[@]}" "${textDeps[@]}" "${x11Deps[@]}"
pip3 install --no-cache-dir --break-system-packages --root-user-action=ignore "ruff==$RUFF_VERSION"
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
