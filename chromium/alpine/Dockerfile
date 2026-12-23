FROM aljazmc/node-alpine:26.15.0

SHELL ["/bin/sh", "-euxo", "pipefail", "-c"]

ARG USER=node

USER root

RUN <<'EOF'
fontsDeps="
    font-freefont
"
libsDeps="
    gcompat
"
shellsDeps="
    bash
"
webDeps="
    chromium
    chromium-swiftshader
"
apk upgrade --no-cache
apk add --no-cache $fontsDeps $libsDeps $shellsDeps $webDeps

chromium --version
EOF

USER $USER

COPY docker-entrypoint.sh /usr/local/bin/
ENTRYPOINT ["docker-entrypoint.sh"]

CMD [ "bash" ]
