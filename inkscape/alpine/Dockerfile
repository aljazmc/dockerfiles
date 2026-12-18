FROM alpine:3.25.1

SHELL ["/bin/sh", "-euxo", "pipefail", "-c"]

ARG INKSCAPE_VERSION=1.4.2 \
    RUFF_VERSION=0.17.7 \
    USER=inkscape

ENV LANG=C \
    LC_ALL=C \
    PYTHONPATH=/usr/share/inkscape/extensions \
    PATH="$PATH:/home/$USER"

RUN <<'EOF'
runtimeDeps="
    aspell
    aspell-en
    bash
    doas
    fig2dev
    findutils
    font-dejavu
    gcompat
    ghostscript
    imagemagick
    inkscape~$INKSCAPE_VERSION
    libwmf
    rsvg-convert
    ruby
    xterm
    xvfb-run
"
python="
    gtksourceview4
    py3-beautifulsoup4
    py3-cairo
    py3-cssselect
    py3-gobject3
    py3-html5lib
    py3-lxml
    py3-numpy
    py3-packaging
    py3-parsing
    py3-pillow
    py3-pip
    py3-platformdirs
    py3-pyserial
    py3-requests
    py3-tinycss2
    python3
"
## packing, checking and uploading extensions
extensionDeps="
    ca-certificates
    curl
    libxml2-utils
    py3-pytest
    unzip
    zip
"
libraries="
    libxcursor
    libxi
    libxinerama
    libxkbcommon
    libxkbcommon-x11
    libxrandr
    libxscrnsaver
    mesa-dri-gallium
    mesa-egl
    mesa-gl
    wayland-libs-client
    wayland-libs-cursor
    wayland-libs-egl
"
apk upgrade --no-cache
apk add --no-cache $runtimeDeps $python $extensionDeps $libraries

# scour is only packaged in Alpine's testing repository
pip3 install --no-cache-dir --break-system-packages scour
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
