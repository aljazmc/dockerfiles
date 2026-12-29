FROM debian:13.8

SHELL ["/bin/bash", "-euxo", "pipefail", "-c"]

ARG DEBIAN_FRONTEND=noninteractive \
    FLUIDSYNTH_VERSION=2.4.4 \
    RUFF_VERSION=0.17.7 \
    USER=fluidsynth

ENV LANG=C \
    LC_ALL=C \
    PATH="$PATH:/home/$USER"

RUN <<'EOF'
adminDeps=(
    sudo
)
libsDeps=(
    libpulse0
)
pythonDeps=(
    python3
    python3-aubio
    python3-mido
    python3-mutagen
    python3-numpy
    python3-pip
    python3-pytest
    python3-rtmidi
    python3-scipy
    python3-soundfile
    python3-soxr
    python3-venv
)
soundDeps=(
    fluid-soundfont-gm
    "fluidsynth=$FLUIDSYNTH_VERSION*"
    ladspa-sdk
    pipewire-alsa
    swh-plugins
)
videoDeps=(
    ffmpeg
)
apt-get update
apt-get upgrade -y
apt-get install -y --no-install-recommends "${adminDeps[@]}" "${libsDeps[@]}" "${pythonDeps[@]}" "${soundDeps[@]}" "${videoDeps[@]}"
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
