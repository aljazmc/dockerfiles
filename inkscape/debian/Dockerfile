FROM debian:13.8

SHELL ["/bin/bash", "-euxo", "pipefail", "-c"]

ARG DEBIAN_FRONTEND=noninteractive \
    INKSCAPE_VERSION=1.4 \
    RUFF_VERSION=0.17.7 \
    USER=inkscape

ENV LANG=C \
    LC_ALL=C \
    PYTHONPATH=/usr/share/inkscape/extensions \
    PATH="$PATH:/home/$USER"

RUN <<'EOF'
adminDeps=(
    sudo
)
fontsDeps=(
    fonts-dejavu
)
graphicsDeps=(
    fig2dev
    imagemagick
    "inkscape=$INKSCAPE_VERSION-*"
    librsvg2-bin
    libwmf-bin
    optipng
    pngquant
    potrace
)
introspectionDeps=(
    gir1.2-gtk-3.0
    gir1.2-gtksource-4
)
libsDeps=(
    libegl1
    libgl1
    libgl1-mesa-dri
    libglx-mesa0
    libwayland-client0
    libwayland-cursor0
    libwayland-egl1
    libxcursor1
    libxi6
    libxinerama1
    libxkbcommon-x11-0
    libxkbcommon0
    libxrandr2
    libxss1
)
miscDeps=(
    ca-certificates
)
perlDeps=(
    libimage-magick-perl
)
pythonDeps=(
    python3
    python3-bs4
    python3-cairo
    python3-cairosvg
    python3-cssselect
    python3-gi
    python3-gi-cairo
    python3-html5lib
    python3-lxml
    python3-numpy
    python3-packaging
    python3-pil
    python3-pip
    python3-platformdirs
    python3-pyclipper
    python3-pyparsing
    python3-pypdf
    python3-pytest
    python3-pytest-xdist
    python3-pyvirtualdisplay
    python3-qrcode
    python3-reportlab
    python3-requests
    python3-scour
    python3-serial
    python3-shapely
    python3-svg.path
    python3-svgelements
    python3-svglib
    python3-svgwrite
    python3-tinycss2
    python3-webencodings
)
rubyDeps=(
    ruby
)
textDeps=(
    aspell
    aspell-en
    ghostscript
    libxml2-utils
    poppler-utils
    qpdf
    xsltproc
)
utilsDeps=(
    unzip
    zip
)
webDeps=(
    curl
)
x11Deps=(
    xauth
    xterm
    xvfb
)
apt-get update
apt-get upgrade -y
apt-get install -y --no-install-recommends "${adminDeps[@]}" "${fontsDeps[@]}" "${graphicsDeps[@]}" "${introspectionDeps[@]}" "${libsDeps[@]}" "${miscDeps[@]}" "${perlDeps[@]}" "${pythonDeps[@]}" "${rubyDeps[@]}" "${textDeps[@]}" "${utilsDeps[@]}" "${webDeps[@]}" "${x11Deps[@]}"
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
