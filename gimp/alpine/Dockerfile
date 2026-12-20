FROM alpine:3.25.1

SHELL ["/bin/sh", "-euxo", "pipefail", "-c"]

ARG GIMP_VERSION=3.2 \
    RUFF_VERSION=0.17.7 \
    USER=gimp

ENV GIMP=gimp-console \
    LANG=C \
    LC_ALL=C \
    PATH="$PATH:/home/$USER"

RUN <<'EOF'
runtimeDeps="
    bash
    doas
    findutils
    font-dejavu
    gcompat
    ghostscript
    gimp~$GIMP_VERSION
    imagemagick
    libheif-aom
    libheif-x265
    xvfb-run
"
python="
    py3-gobject3
    py3-pillow
    py3-pip
    py3-pytest
    python3
"
apk upgrade --no-cache
apk add --no-cache $runtimeDeps $python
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
