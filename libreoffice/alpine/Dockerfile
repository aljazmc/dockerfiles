# the fonts of libreoffice-debian: Alpine packages neither TeX Gyre, Quicksand
# nor Tuffy, and documents keep their line breaks only with the same files
FROM debian:13.8 AS fonts

SHELL ["/bin/bash", "-euxo", "pipefail", "-c"]

ARG DEBIAN_FRONTEND=noninteractive

RUN <<'EOF'
fontsDeps=(
    fonts-dejavu
    fonts-lato
    fonts-liberation
    fonts-liberation-sans-narrow
    fonts-noto-mono
    fonts-quicksand
    fonts-texgyre
    fonts-tuffy
    fonts-urw-base35
)
apt-get update
apt-get upgrade -y
apt-get install -y --no-install-recommends "${fontsDeps[@]}"
apt-get dist-clean

# the files behind the links into other folders, and the licenses
mkdir -p /out/licenses
cp -RL /usr/share/fonts /out/fonts
cp -RL /usr/share/texmf/fonts/opentype/public/tex-gyre /out/fonts
for copyright in /usr/share/doc/fonts-*/copyright; do
    mkdir -p "/out/licenses/$(basename "$(dirname "$copyright")")"
    cp "$copyright" "/out/licenses/$(basename "$(dirname "$copyright")")/"
done
EOF

FROM alpine:3.25.1

SHELL ["/bin/sh", "-euxo", "pipefail", "-c"]

ARG LIBREOFFICE_VERSION=25.8 \
    RUFF_VERSION=0.17.7 \
    USER=libreoffice

ENV LANG=C.UTF-8 \
    LC_ALL=C.UTF-8 \
    PYTHONPATH=/usr/lib/libreoffice/program \
    PATH="$PATH:/home/$USER"

COPY --from=fonts /out/fonts /usr/share/fonts/debian
COPY --from=fonts /out/licenses /usr/share/licenses/debian-fonts

RUN <<'EOF'
adminDeps="
    doas
"
dictionariesDeps="
    hunspell-en-us
    hyphen-en
"
editorsDeps="
    libreoffice-calc~$LIBREOFFICE_VERSION
    libreoffice-draw~$LIBREOFFICE_VERSION
    libreoffice-impress~$LIBREOFFICE_VERSION
    libreoffice-math~$LIBREOFFICE_VERSION
    libreoffice-writer~$LIBREOFFICE_VERSION
"
fontsDeps="
    fontconfig
"
graphicsDeps="
    imagemagick
"
libsDeps="
    gcompat
    libxml2-utils
"
miscDeps="
    ca-certificates
"
pythonDeps="
    py3-cryptography
    py3-lxml
    py3-pillow
    py3-pip
    py3-pypdf
    py3-pytest
    py3-pytest-xdist
    py3-xlsxwriter
    python3
"
shellsDeps="
    bash
"
utilsDeps="
    findutils
    poppler-utils
    qpdf
    unzip
    zip
"
webDeps="
    curl
"
x11Deps="
    xvfb-run
"
apk upgrade --no-cache
apk add --no-cache $adminDeps $dictionariesDeps $editorsDeps $fontsDeps $graphicsDeps $libsDeps $miscDeps $pythonDeps $shellsDeps $utilsDeps $webDeps $x11Deps
pip3 install --no-cache-dir --break-system-packages "ruff==$RUFF_VERSION"
fc-cache -f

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
