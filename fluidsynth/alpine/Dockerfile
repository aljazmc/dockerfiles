FROM alpine:3.25.1

SHELL ["/bin/sh", "-euxo", "pipefail", "-c"]

ARG FLUIDSYNTH_VERSION=2.6.3 \
    RUFF_VERSION=0.17.7 \
    USER=fluidsynth

ENV LANG=C \
    LC_ALL=C \
    PATH="$PATH:/home/$USER" \
    SOUNDFONT=/usr/share/soundfonts/default.sf2

RUN <<'EOF'
adminDeps="
    doas
"
libsDeps="
    gcompat
    libpulse
"
pythonDeps="
    py3-mutagen
    py3-numpy
    py3-pip
    py3-pytest
    py3-scipy
    python3
"
shellsDeps="
    bash
"
soundDeps="
    fluidsynth~$FLUIDSYNTH_VERSION
    ladspa
    pipewire-alsa
    soundfont-timgm
    zam-plugins-ladspa
"
utilsDeps="
    findutils
"
videoDeps="
    ffmpeg
"
apk upgrade --no-cache
apk add --no-cache $adminDeps $libsDeps $pythonDeps $shellsDeps $soundDeps $utilsDeps $videoDeps
pip3 install --no-cache-dir --break-system-packages "ruff==$RUFF_VERSION"

addgroup -g 1000 "$USER"
adduser -u 1000 -G "$USER" -s /bin/sh -D "$USER"
echo "permit nopass :$USER as root" > /etc/doas.d/doas.conf
EOF

USER $USER
WORKDIR /home/$USER

COPY --from=koalaman/shellcheck:v0.12.0 /bin/shellcheck /usr/local/bin/
COPY --chmod="+x" docker-entrypoint.sh /usr/local/bin/
ENTRYPOINT ["docker-entrypoint.sh"]

CMD [ "sh" ]
