FROM alpine:3.25.1

SHELL ["/bin/sh", "-euxo", "pipefail", "-c"]

ARG BLENDER_VERSION=5.2 \
    RUFF_VERSION=0.17.7 \
    USER=blender

ENV LANG=C \
    LC_ALL=C \
    PATH="$PATH:/home/$USER"

RUN <<'EOF'
adminDeps="
    doas
"
graphicsDeps="
    blender-headless~$BLENDER_VERSION
    blender-shared~$BLENDER_VERSION
    blender~$BLENDER_VERSION
    imagemagick
"
libsDeps="
    gcompat
    libdecor
    libpulse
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
    mesa-vulkan-ati
    mesa-vulkan-intel
    mesa-vulkan-nouveau
    mesa-vulkan-swrast
    mimalloc3
    vulkan-loader
    wayland-libs-client
    wayland-libs-cursor
    wayland-libs-egl
"
miscDeps="
    ca-certificates
"
pythonDeps="
    py3-blender
    py3-cattrs
    py3-numpy
    py3-openimageio
    py3-osl
    py3-pillow
    py3-pip
    py3-pytest
    py3-requests
"
shellsDeps="
    bash
"
soundDeps="
    pipewire-alsa
"
utilsDeps="
    findutils
    unzip
    zip
"
videoDeps="
    ffmpeg
"
webDeps="
    curl
"
x11Deps="
    xterm
    xvfb-run
"
apk upgrade --no-cache
apk add --no-cache $adminDeps $graphicsDeps $libsDeps $miscDeps $pythonDeps $shellsDeps $soundDeps $utilsDeps $videoDeps $webDeps $x11Deps
pip3 install --no-cache-dir --break-system-packages "ruff==$RUFF_VERSION"

addgroup -g 1000 "$USER"
adduser -u 1000 -G "$USER" -s /bin/sh -D "$USER"
echo "permit nopass :$USER as root" > /etc/doas.d/doas.conf
EOF

# Blender 5.1.2 often crashes in its PLY exporter with the allocator of musl
ENV LD_PRELOAD=/usr/lib/libmimalloc.so.3

USER $USER
WORKDIR /home/$USER

COPY --from=koalaman/shellcheck:v0.12.0 /bin/shellcheck /usr/local/bin/
COPY --chmod="+x" docker-entrypoint.sh /usr/local/bin/
ENTRYPOINT ["docker-entrypoint.sh"]

CMD [ "sh" ]
