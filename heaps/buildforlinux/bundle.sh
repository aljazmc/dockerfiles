#!/bin/bash
set -e

# a .hl file of bytecode, run by hl, or an executable of HL/C
INPUT="${1:-hello.hl}"
NAME="$(basename "${INPUT%.hl}")"
DIST="dist/$NAME"
HDLLS=(fmt heaps openal sdl ui uv)
BUNDLE_LIBS="libSDL3|libopenal|libpng16|libturbojpeg|libvorbis|libogg|libuv|libsndio|libdecor|libmbed|libsqlite3"

rm -rf "$DIST"
mkdir -p "$DIST"

case "$INPUT" in
    *.hl)
        cp "$INPUT" "$(command -v hl)" "$DIST"/
        RUN="./hl $NAME.hl"
        ;;
    *)
        [ -x "$INPUT" ] || { echo "ERROR: expected a .hl file or an executable"; exit 1; }
        cp "$INPUT" "$DIST/$NAME.bin"
        RUN="./$NAME.bin"
        ;;
esac
cp /usr/local/lib/libhl.so "$DIST"/
for HDLL in "${HDLLS[@]}"; do
    cp /usr/local/lib/"$HDLL".hdll "$DIST"/
done
if [ -d res ]; then
    cp -r res "$DIST"/
fi

ldd "$DIST"/*.hdll "$DIST"/libhl.so \
    | awk '/=> \// {print $3}' \
    | grep -E "/($BUNDLE_LIBS)[^/]*$" \
    | sort -u \
    | xargs -r cp -L -t "$DIST"/

cat <<EOF > "$DIST/$NAME"
#!/bin/sh
cd "\$(dirname "\$0")"
export LD_LIBRARY_PATH="\$PWD\${LD_LIBRARY_PATH:+:\$LD_LIBRARY_PATH}"
exec $RUN "\$@"
EOF
chmod +x "$DIST/$NAME"

tar -czf "dist/$NAME.tar.gz" -C dist "$NAME"
