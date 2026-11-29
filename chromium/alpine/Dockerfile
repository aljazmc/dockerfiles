FROM aljazmc/node-alpine:26.13.1

SHELL ["/bin/sh", "-euxo", "pipefail", "-c"]

ARG USER=node

USER root

RUN <<'EOF'
chromiumDeps="
    bash
    chromium
    chromium-swiftshader
    font-freefont
    gcompat
"
apk upgrade --no-cache
apk add --no-cache $chromiumDeps

chromium --version
EOF

USER $USER

COPY docker-entrypoint.sh /usr/local/bin/
ENTRYPOINT ["docker-entrypoint.sh"]

CMD [ "bash" ]
