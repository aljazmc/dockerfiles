FROM aljazmc/node-debian:26.13.1

SHELL ["/bin/bash", "-euxo", "pipefail", "-c"]

ARG DEBIAN_FRONTEND=noninteractive \
    USER=node

USER root

RUN <<'EOF'
chromiumDeps=(
    chromium
    fonts-freefont-ttf
)
apt-get update
apt-get upgrade -y
apt-get install -y --no-install-recommends "${chromiumDeps[@]}"
apt-get dist-clean

chromium --version
EOF

USER $USER

COPY docker-entrypoint.sh /usr/local/bin/
ENTRYPOINT ["docker-entrypoint.sh"]

CMD [ "bash" ]
