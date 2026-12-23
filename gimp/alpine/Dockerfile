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
adminDeps="
    doas
"
fontsDeps="
    font-dejavu
"
graphicsDeps="
    gimp~$GIMP_VERSION
    imagemagick
"
libsDeps="
    gcompat
    libheif-aom
    libheif-x265
"
pythonDeps="
    py3-gobject3
    py3-pillow
    py3-pip
    py3-pytest
    python3
"
shellsDeps="
    bash
"
textDeps="
    ghostscript
"
utilsDeps="
    findutils
"
x11Deps="
    xvfb-run
"
apk upgrade --no-cache
apk add --no-cache $adminDeps $fontsDeps $graphicsDeps $libsDeps $pythonDeps $shellsDeps $textDeps $utilsDeps $x11Deps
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
