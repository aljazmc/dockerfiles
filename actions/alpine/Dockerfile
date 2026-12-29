FROM alpine:3.25.1

SHELL ["/bin/sh", "-euxo", "pipefail", "-c"]

ARG TARGETARCH \
    COMPOSER_VERSION="2.11.4" \
    COREPACK_VERSION="0.37.0" \
    NODE_VERSION="26.15.0" \
    PHPCS_VERSION="3.13.6" \
    PHPSTAN_VERSION="2.4.0" \
    PHPUNIT_VERSION="13.5.4" \
    PHP_CS_FIXER_VERSION="3.95.33" \
    PHP_VERSION="8.5" \
    RUFF_VERSION="0.17.7" \
    USER=actions \
    WPCS_VERSION="3.4.1"

ENV COREPACK_ENABLE_DOWNLOAD_PROMPT=0 \
    PATH="$PATH:/home/$USER:/home/$USER/.yarn/releases"

RUN <<EOF
adminDeps="
    doas
    docker
    docker-cli-compose
"
fontsDeps="
    font-dejavu
"
graphicsDeps="
    imagemagick
"
libsDeps="
    gcompat
    libstdc++
"
miscDeps="
    ca-certificates
"
phpDeps="
    php85-bcmath
    php85-ctype
    php85-curl
    php85-dom
    php85-exif
    php85-fileinfo
    php85-gd
    php85-iconv
    php85-intl
    php85-mbstring
    php85-mysqli
    php85-openssl
    php85-pcntl
    php85-pdo_mysql
    php85-pdo_sqlite
    php85-pecl-pcov
    php85-phar
    php85-posix
    php85-session
    php85-simplexml
    php85-sodium
    php85-sqlite3
    php85-tokenizer
    php85-xml
    php85-xmlreader
    php85-xmlwriter
    php85-zip
    php85~$PHP_VERSION
"
pythonDeps="
    py3-cattrs
    py3-numpy
    py3-pillow
    py3-pip
    py3-pytest
    py3-requests
"
shellsDeps="
    bash
"
utilsDeps="
    findutils
"
vcsDeps="
    git
"
videoDeps="
    ffmpeg
"
webDeps="
    curl
    firefox
"
x11Deps="
    xvfb
    xvfb-run
"
apk upgrade --no-cache
apk add --no-cache $adminDeps $fontsDeps $graphicsDeps $libsDeps $miscDeps $phpDeps $pythonDeps $shellsDeps $utilsDeps $vcsDeps $videoDeps $webDeps $x11Deps
pip3 install --no-cache-dir --break-system-packages "ruff==$RUFF_VERSION"

addgroup -g 1000 "$USER"
adduser -u 1000 -G "$USER" -s /bin/sh -D "$USER"
echo "permit nopass :$USER as root" > /etc/doas.d/doas.conf
addgroup "$USER" docker

ARCH=""
case "${TARGETARCH}" in
    amd64) ARCH='x64' ;;
    arm64) ARCH='arm64' ;;
    *) echo "Unsupported architecture: ${TARGETARCH}"; exit 1 ;;
esac

NODE_TARBALL="node-v${NODE_VERSION}-linux-${ARCH}-musl.tar.xz"

curl -fsSLO --compressed "https://unofficial-builds.nodejs.org/download/release/v${NODE_VERSION}/${NODE_TARBALL}"
curl -fsSLO --compressed "https://unofficial-builds.nodejs.org/download/release/v${NODE_VERSION}/SHASUMS256.txt"

grep "${NODE_TARBALL}\$" SHASUMS256.txt | sha256sum -c -
tar -xJf "${NODE_TARBALL}" -C /usr/local --strip-components=1 --no-same-owner
ln -s /usr/local/bin/node /usr/local/bin/nodejs

rm "${NODE_TARBALL}" SHASUMS256.txt

if [ "$ARCH" = "x64" ]; then
find /usr/local/include/node/openssl/archs -mindepth 1 -maxdepth 1 | sed "/linux-x86_64/d" | xargs -I {} rm -rf {}
else
find /usr/local/include/node/openssl/archs -mindepth 1 -maxdepth 1 | sed "/linux-arm64/d" | xargs -I {} rm -rf {}
fi

rm -rf /tmp/*

ln -sf php85 /usr/bin/php
# as on Debian, whose PHP has no limit on the command line
echo "memory_limit = -1" > /etc/php85/conf.d/99_cli.ini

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
