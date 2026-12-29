FROM debian:13.8

SHELL ["/bin/bash", "-euxo", "pipefail", "-c"]

ARG TARGETARCH \
    COMPOSER_VERSION="2.11.4" \
    COREPACK_VERSION="0.37.0" \
    DEBIAN_FRONTEND=noninteractive \
    NODE_VERSION="26.15.0" \
    PHPCS_VERSION="3.13.6" \
    PHPSTAN_VERSION="2.4.0" \
    PHPUNIT_VERSION="13.5.4" \
    PHP_CS_FIXER_VERSION="3.95.33" \
    PHP_VERSION="8.4" \
    RUFF_VERSION="0.17.7" \
    USER=actions \
    WPCS_VERSION="3.4.1"

ENV COREPACK_ENABLE_DOWNLOAD_PROMPT=0 \
    PATH="$PATH:/home/$USER:/home/$USER/.yarn/releases:/opt/hostedtoolcache/ruff/$RUFF_VERSION/x86_64"

RUN <<'EOF'
adminDeps=(
    containerd.io
    docker-buildx-plugin
    docker-ce
    docker-ce-cli
    docker-compose-plugin
    sudo
)
graphicsDeps=(
    imagemagick
)
libsDeps=(
    libatomic1
)
miscDeps=(
    ca-certificates
)
phpDeps=(
    "php$PHP_VERSION-bcmath"
    "php$PHP_VERSION-cli"
    "php$PHP_VERSION-curl"
    "php$PHP_VERSION-gd"
    "php$PHP_VERSION-intl"
    "php$PHP_VERSION-mbstring"
    "php$PHP_VERSION-mysql"
    "php$PHP_VERSION-pcov"
    "php$PHP_VERSION-sqlite3"
    "php$PHP_VERSION-xml"
    "php$PHP_VERSION-zip"
)
pythonDeps=(
    python-is-python3
    python3
    python3-mido
    python3-numpy
    python3-pil
    python3-pip
    python3-pytest
    python3-pyvirtualdisplay
    python3-rtmidi
    python3-venv
)
utilsDeps=(
    dirmngr
    gpg
    gpg-agent
    tar
    unzip
    xz-utils
)
vcsDeps=(
    git
)
videoDeps=(
    ffmpeg
)
webDeps=(
    curl
    firefox-esr
)
x11Deps=(
    xauth
    xvfb
)

ARCH=""
case "${TARGETARCH}" in
    amd64) ARCH='x64' ;;
    arm64) ARCH='arm64' ;;
    *) echo "Unsupported architecture: ${TARGETARCH}"; exit 1 ;;
esac

apt-get update
apt-get upgrade -y
apt-get install -y --no-install-recommends "${graphicsDeps[@]}" "${libsDeps[@]}" "${miscDeps[@]}" "${phpDeps[@]}" "${pythonDeps[@]}" "${utilsDeps[@]}" "${vcsDeps[@]}" "${videoDeps[@]}" "${webDeps[@]}" "${x11Deps[@]}"
pip3 install --no-cache-dir --break-system-packages --root-user-action=ignore "ruff==$RUFF_VERSION"
apt-get dist-clean

install -m 0755 -d /etc/apt/keyrings
curl -fsSL https://download.docker.com/linux/debian/gpg -o /etc/apt/keyrings/docker.asc
chmod a+r /etc/apt/keyrings/docker.asc

echo "Types: deb" > /etc/apt/sources.list.d/docker.sources
echo "URIs: https://download.docker.com/linux/debian" >> /etc/apt/sources.list.d/docker.sources
echo "Suites: trixie" >> /etc/apt/sources.list.d/docker.sources
echo "Components: stable" >> /etc/apt/sources.list.d/docker.sources
if [ "$ARCH" = "x64" ]; then
echo "Architectures: amd64" >> /etc/apt/sources.list.d/docker.sources
else
echo "Architectures: arm64" >> /etc/apt/sources.list.d/docker.sources
fi
echo "Signed-By: /etc/apt/keyrings/docker.asc" >> /etc/apt/sources.list.d/docker.sources

apt-get update
apt-get upgrade -y
apt-get install -y --no-install-recommends "${adminDeps[@]}"

groupadd --gid 1000 "$USER"
useradd --uid 1000 --gid "$USER" --shell /bin/bash --create-home "$USER"
echo "$USER:$USER" | chpasswd
echo "${USER} ALL=(ALL) NOPASSWD:ALL" > "/etc/sudoers.d/90-$USER"
usermod -aG docker "$USER"

for key in 5BE8A3F6C8A5C01D106C0AD820B1A390B168D356 DD792F5973C6DE52C432CBDAC77ABFA00DDBF2B7 CC68F5A3106FF448322E48ED27F5E38D5B0A215F 8FCCA13FEF1D0C2E91008E09770F7A9A5AE15600 890C08DB8579162FEE0DF9DB8BEAB4DFCF555EF4 C82FA3AE1CBEDC6BE46B9360C43CEC45C17AB93C 108F52B48DB57BB0CC439B2997B01419BD92F80A A363A499291CBBC940DD62E41F10027AF002F8B0;
do
    { gpg --batch --keyserver hkps://keys.openpgp.org --recv-keys "$key" && gpg --batch --fingerprint "$key"; } || \
    { gpg --batch --keyserver keyserver.ubuntu.com --recv-keys "$key" && gpg --batch --fingerprint "$key"; } ;
done

NODE_TARBALL="node-v${NODE_VERSION}-linux-${ARCH}.tar.xz"

curl -fsSLO --compressed "https://nodejs.org/dist/v${NODE_VERSION}/${NODE_TARBALL}"
curl -fsSLO --compressed "https://nodejs.org/dist/v${NODE_VERSION}/SHASUMS256.txt.asc"

gpg --batch --decrypt --output SHASUMS256.txt SHASUMS256.txt.asc
gpgconf --kill all
rm -rf ~/.gnupg
grep "${NODE_TARBALL}\$" SHASUMS256.txt | sha256sum -c -
tar -xJf "${NODE_TARBALL}" -C /usr/local --strip-components=1 --no-same-owner
ln -s /usr/local/bin/node /usr/local/bin/nodejs

rm "${NODE_TARBALL}" SHASUMS256.txt.asc SHASUMS256.txt
rm -rf /tmp/*

# Composer, and the PHP tools, each in a folder of its own as their dependencies
# may conflict. Projects bring their own versions in vendor/bin with Composer.
cd /tmp
curl -fsSLO "https://getcomposer.org/download/${COMPOSER_VERSION}/composer.phar"
curl -fsSL "https://getcomposer.org/download/${COMPOSER_VERSION}/composer.phar.sha256sum" | sha256sum -c -
install -m 0755 composer.phar /usr/local/bin/composer
rm composer.phar

export COMPOSER_ALLOW_SUPERUSER=1 COMPOSER_HOME=/tmp/composer
tool() {
    dir="/opt/php/$1"
    shift
    mkdir -p "$dir"
    composer --working-dir="$dir" --no-interaction --quiet init --name=aljazmc/tool
    composer --working-dir="$dir" --no-interaction config allow-plugins.dealerdirect/phpcodesniffer-composer-installer true
    composer --working-dir="$dir" --no-interaction --no-progress require --update-no-dev "$@"
}
tool phpunit "phpunit/phpunit:$PHPUNIT_VERSION"
tool phpcs "squizlabs/php_codesniffer:$PHPCS_VERSION" "wp-coding-standards/wpcs:$WPCS_VERSION"
tool php-cs-fixer "friendsofphp/php-cs-fixer:$PHP_CS_FIXER_VERSION"
tool phpstan "phpstan/phpstan:$PHPSTAN_VERSION"
for bin in phpcs/phpcs phpcs/phpcbf php-cs-fixer/php-cs-fixer phpstan/phpstan; do
    ln -s "/opt/php/${bin%/*}/vendor/bin/${bin#*/}" /usr/local/bin/
done
# Without a phpunit.xml, PHPUnit keeps its result cache next to the script that was
# started, where only root may write: have it in the working directory.
cat > /usr/local/bin/phpunit <<'PHP'
#!/usr/bin/env php
<?php
$_SERVER['PHP_SELF'] = getcwd() . '/.phpunit-launcher';
require '/opt/php/phpunit/vendor/bin/phpunit';
PHP
chmod 0755 /usr/local/bin/phpunit
rm -rf /tmp/*

docker --version
php --version
node --version
npm --version
EOF

RUN npm install -g "corepack@$COREPACK_VERSION"

USER $USER
WORKDIR /home/$USER

COPY --from=koalaman/shellcheck:v0.12.0 /bin/shellcheck /usr/local/bin/
COPY docker-entrypoint.sh /usr/local/bin/
ENTRYPOINT ["docker-entrypoint.sh"]

CMD [ "bash" ]
