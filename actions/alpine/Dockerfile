FROM alpine:3.25.0

SHELL ["/bin/sh", "-euxo", "pipefail", "-c"]

ARG TARGETARCH \
    COMPOSER_VERSION="2.11.3" \
    COREPACK_VERSION="0.36.0" \
    NODE_VERSION="26.13.1" \
    PHPCS_VERSION="3.13.6" \
    PHPSTAN_VERSION="2.3.7" \
    PHPUNIT_VERSION="13.4.8" \
    PHP_CS_FIXER_VERSION="3.95.32" \
    PHP_VERSION="8.4" \
    RUFF_VERSION="0.17.7" \
    USER=actions \
    WPCS_VERSION="3.4.1"

ENV COREPACK_ENABLE_DOWNLOAD_PROMPT=0 \
    PATH="$PATH:/home/$USER:/home/$USER/.yarn/releases"

RUN <<EOF
runtimeDeps="
    bash
    ca-certificates
    curl
    doas
    ffmpeg
    findutils
    gcompat
    git
    libstdc++
"
pythonDeps="
    py3-cattrs
    py3-numpy
    py3-pip
    py3-pytest
    py3-requests
"
phpDeps="
    php84~$PHP_VERSION
    php84-bcmath
    php84-ctype
    php84-curl
    php84-dom
    php84-exif
    php84-fileinfo
    php84-gd
    php84-iconv
    php84-intl
    php84-mbstring
    php84-mysqli
    php84-openssl
    php84-pcntl
    php84-pdo_mysql
    php84-pdo_sqlite
    php84-pecl-pcov
    php84-phar
    php84-posix
    php84-session
    php84-simplexml
    php84-sodium
    php84-sqlite3
    php84-tokenizer
    php84-xml
    php84-xmlreader
    php84-xmlwriter
    php84-zip
"
dockerDeps="
    docker
    docker-cli-compose
"
apk upgrade --no-cache
apk add --no-cache $runtimeDeps $pythonDeps $phpDeps $dockerDeps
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

ln -sf php84 /usr/bin/php
# as on Debian, whose PHP has no limit on the command line
echo "memory_limit = -1" > /etc/php84/conf.d/99_cli.ini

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
