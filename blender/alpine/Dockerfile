FROM alpine:3.25.1

SHELL ["/bin/sh", "-euxo", "pipefail", "-c"]

ARG BLENDER_VERSION=5.2 \
    RUFF_VERSION=0.17.7 \
    USER=blender

ENV LANG=C \
    LC_ALL=C \
    PATH="$PATH:/home/$USER"

RUN <<'EOF'
runtimeDeps="
    bash
    blender~$BLENDER_VERSION
    blender-headless~$BLENDER_VERSION
    blender-shared~$BLENDER_VERSION
    doas
    ffmpeg
    findutils
    gcompat
    imagemagick
    libpulse
    mimalloc3
    pipewire-alsa
    py3-blender
    py3-cattrs
    py3-numpy
    py3-pip
    py3-pytest
    py3-requests
    xterm
    xvfb-run
"
## packing, checking and uploading extensions
extensionDeps="
    ca-certificates
    curl
    libxml2-utils
    unzip
    zip
"
libraries="
    libdecor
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
    mesa-vulkan-ati
    mesa-vulkan-intel
    mesa-vulkan-nouveau
    mesa-vulkan-swrast
    vulkan-loader
    wayland-libs-client
    wayland-libs-cursor
    wayland-libs-egl
"
apk upgrade --no-cache
apk add --no-cache $runtimeDeps $extensionDeps $libraries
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
