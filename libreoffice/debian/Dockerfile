FROM debian:13.8

SHELL ["/bin/bash", "-euxo", "pipefail", "-c"]

ARG DEBIAN_FRONTEND=noninteractive \
    LIBREOFFICE_VERSION=26.8.3 \
    RUFF_VERSION=0.17.7 \
    USER=libreoffice

ENV LANG=C.UTF-8 \
    LC_ALL=C.UTF-8 \
    PATH="$PATH:/home/$USER"

RUN <<'EOF'
adminDeps=(
    sudo
)
editorsDeps=(
    "libreoffice-calc=4:$LIBREOFFICE_VERSION*"
    "libreoffice-draw=4:$LIBREOFFICE_VERSION*"
    "libreoffice-impress=4:$LIBREOFFICE_VERSION*"
    "libreoffice-writer=4:$LIBREOFFICE_VERSION*"
)
fontsDeps=(
    fontconfig
    fonts-dejavu
    fonts-lato
    fonts-liberation
    fonts-liberation-sans-narrow
    fonts-noto-mono
    fonts-quicksand
    fonts-texgyre
    fonts-tuffy
    fonts-urw-base35
)
graphicsDeps=(
    imagemagick
)
miscDeps=(
    ca-certificates
)
pythonDeps=(
    "libreoffice-script-provider-python=4:$LIBREOFFICE_VERSION*"
    python3
    python3-pil
    python3-pip
    python3-pytest
    python3-pyvirtualdisplay
    "python3-uno=4:$LIBREOFFICE_VERSION*"
    python3-venv
)
textDeps=(
    libxml2-utils
)
utilsDeps=(
    poppler-utils
    unzip
    zip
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
apt-get install -y --no-install-recommends "${adminDeps[@]}" "${editorsDeps[@]}" "${fontsDeps[@]}" "${graphicsDeps[@]}" "${miscDeps[@]}" "${pythonDeps[@]}" "${textDeps[@]}" "${utilsDeps[@]}" "${webDeps[@]}" "${x11Deps[@]}"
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
