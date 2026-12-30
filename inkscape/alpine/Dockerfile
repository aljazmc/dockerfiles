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
adminDeps="
    doas
"
fontsDeps="
    font-dejavu
    font-liberation
"
graphicsDeps="
    fig2dev
    imagemagick
    inkscape~$INKSCAPE_VERSION
    optipng
    pngquant
    potrace
    rsvg-convert
"
libsDeps="
    gcompat
    gtksourceview4
    libwmf
    libxcursor
    libxi
    libxinerama
    libxkbcommon
    libxkbcommon-x11
    libxml2-utils
    libxrandr
    libxscrnsaver
    mesa-dri-gallium
    mesa-egl
    mesa-gl
    wayland-libs-client
    wayland-libs-cursor
    wayland-libs-egl
"
miscDeps="
    ca-certificates
"
pythonDeps="
    py3-appdirs
    py3-beautifulsoup4
    py3-brotli
    py3-cairo
    py3-cairosvg
    py3-cssselect
    py3-fonttools
    py3-gobject3
    py3-html5lib
    py3-lxml
    py3-numpy
    py3-packaging
    py3-parsing
    py3-pillow
    py3-pip
    py3-platformdirs
    py3-pyclipper
    py3-pypdf
    py3-pyserial
    py3-pytest
    py3-pytest-xdist
    py3-qrcode
    py3-requests
    py3-shapely
    py3-skia-pathops
    py3-svgpath
    py3-tinycss2
    python3
"
rubyDeps="
    ruby
"
shellsDeps="
    bash
"
textDeps="
    aspell
    aspell-en
    ghostscript
    poppler-utils
    qpdf
    typst
"
utilsDeps="
    findutils
    unzip
    zip
"
webDeps="
    curl
"
x11Deps="
    xterm
    xvfb-run
"
apk upgrade --no-cache
apk add --no-cache $adminDeps $fontsDeps $graphicsDeps $libsDeps $miscDeps $pythonDeps $rubyDeps $shellsDeps $textDeps $utilsDeps $webDeps $x11Deps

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
