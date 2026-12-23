FROM alpine:3.25.1

ARG TARGETARCH

ENV USER=aljazmc

SHELL ["/bin/sh", "-euxo", "pipefail", "-c"]

RUN <<EOT
adminDeps="
    alpine-conf
    doas
    grub
"
kernelDeps="
    squashfs-tools
"
libsDeps="
    gcompat
"
miscDeps="
    ca-certificates
"
netDeps="
    rsync
"
otherosfsDeps="
    mtools
    xorriso
"
utilsDeps="
    abuild
"
vcsDeps="
    git
"
# syslinux, with isohybrid, boots PCs from the ISO; Alpine has it only for x86
if [ "$TARGETARCH" = amd64 ]; then
    adminDeps="$adminDeps syslinux"
fi
apk upgrade --no-cache
apk add --no-cache $adminDeps $kernelDeps $libsDeps $miscDeps $netDeps $otherosfsDeps $utilsDeps $vcsDeps
addgroup -g 1000 "$USER"
adduser -u 1000 -G "$USER" -s /bin/sh -D "$USER"
addgroup "$USER" abuild
echo "permit nopass :$USER as root" > /etc/doas.d/doas.conf
EOT

COPY --from=koalaman/shellcheck:v0.12.0 /bin/shellcheck /usr/local/bin/
COPY --chmod="+x" docker-entrypoint.sh /usr/local/bin/

USER $USER
WORKDIR /home/$USER

ENTRYPOINT ["sh","-c"]

CMD ["docker-entrypoint.sh"]
