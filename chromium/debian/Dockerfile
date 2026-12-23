FROM aljazmc/node-debian:26.15.0

SHELL ["/bin/bash", "-euxo", "pipefail", "-c"]

ARG DEBIAN_FRONTEND=noninteractive \
    USER=node

USER root

RUN <<'EOF'
fontsDeps=(
    fonts-freefont-ttf
)
webDeps=(
    chromium
)
apt-get update
apt-get upgrade -y
apt-get install -y --no-install-recommends "${fontsDeps[@]}" "${webDeps[@]}"
apt-get dist-clean

chromium --version
EOF

USER $USER

COPY docker-entrypoint.sh /usr/local/bin/
ENTRYPOINT ["docker-entrypoint.sh"]

CMD [ "bash" ]
