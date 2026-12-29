FROM alpine:3.25.1

SHELL ["/bin/sh", "-euxo", "pipefail", "-c"]

ARG USER=wine \
    WINE_VERSION=11.21

ENV PATH="$PATH:/home/$USER"

RUN <<'EOF'
adminDeps="
    doas
"
fontsDeps="
    fontconfig
"
graphicsDeps="
    imagemagick
"
libsDeps="
    dbus-libs
    freetype
    gcompat
    gnutls
    libpulse
    libxcomposite
    libxcursor
    libxfixes
    libxinerama
    libxrender
    libxxf86vm
    mesa-dri-gallium
    mesa-egl
    mesa-gl
    mesa-vulkan-ati
    mesa-vulkan-intel
    mesa-vulkan-swrast
    sdl2
    vulkan-loader
"
miscDeps="
    ca-certificates
"
otherosfsDeps="
    wine~$WINE_VERSION
"
pythonDeps="
    py3-pillow
"
soundDeps="
    pipewire-alsa
"
x11Deps="
    xvfb-run
"
apk upgrade --no-cache
apk add --no-cache $adminDeps $fontsDeps $graphicsDeps $libsDeps $miscDeps $otherosfsDeps $pythonDeps $soundDeps $x11Deps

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
