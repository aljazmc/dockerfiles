#!/bin/bash
#
# Smoke tests for every image in this repository: build the image, start a
# container from it and check that the main tools it ships actually run.
#
# Usage: tests/smoke_test.sh [--no-build] [image...]
#
#   --no-build  test the existing aljazmc/<image> images instead of building
#               them first (docker pulls any image that is missing locally)
#   image...    only test these images, e.g. "x11-alpine godot-buildforlinux"
#               (default: every directory with a Dockerfile)
#
# Every image must have a case in smoke(); an image without one fails, so new
# images can't slip through untested.

# The checks are shell code that runs inside the container, so their $vars are
# meant to stay unexpanded here.
# shellcheck disable=SC2016

set -uo pipefail

# the repository: the parent of tests/, or DOCKERFILES_DIR, which the tests
# set to run this on a throwaway directory
ROOT=$(cd "${DOCKERFILES_DIR:-$(dirname "$0")/..}" && pwd)
cd "$ROOT" || exit 1

BUILD=1
if [ "${1:-}" = "--no-build" ]; then
    BUILD=0
    shift
fi

LOG=$(mktemp)
trap 'rm -f "$LOG"' EXIT

# Shared by every check: helpers, plus what all images promise (a uid 1000
# user that can become root without a password).
# kcov-skip-start: the checks run in the containers
PRELUDE='
set -e
need() { for c in "$@"; do command -v "$c" > /dev/null || { echo "missing command: $c"; exit 1; }; done; }
[ "$(id -u)" = 1000 ] || { echo "expected uid 1000, got $(id -u)"; exit 1; }
if command -v doas > /dev/null; then doas true; else sudo -n true; fi
cd "$(mktemp -d)"
'
# kcov-skip-end

# A one-note MIDI file, written with octal escapes so any printf can do it.
MIDI='printf "MThd\000\000\000\006\000\000\000\001\000\140MTrk\000\000\000\014\000\220\074\100\140\200\074\100\000\377\057\000" > note.mid'

SVG='printf "<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"16\" height=\"16\"><rect width=\"16\" height=\"16\" fill=\"red\"/></svg>" > in.svg'

HAXE_MAIN='printf "class Main { static function main() trace(\"smoke ok\"); }\n" > Main.hx'

# smoke <image>: set RUN and CHECK for an image, or return 1 if it has none.
#
# RUN says how CHECK is passed to the container:
#   exec     entrypoint ends in exec "$@", so run it as: sh -c CHECK
#   string   entrypoint runs its arguments as one shell string: CHECK
#   bypass   skip the entrypoint (it needs network to set up): sh -c CHECK
# kcov-skip-start: the checks run in the containers
smoke() {
    case "$1" in
        actions-alpine|actions-debian)
            RUN="exec"
            CHECK='
                need node npm corepack git shellcheck ruff ffmpeg
                node -e "console.log(\"node\", process.version)"
                echo "npm $(npm --version), corepack $(corepack --version)"
                git --version
                shellcheck --version
                ruff version
                ffmpeg -hide_banner -version | head -n1
                # a screenshot of a red page with headless Firefox, measured with
                # ImageMagick, and the screen of a virtual display
                need firefox magick xvfb-run
                firefox --version
                firefox --headless --screenshot "$PWD/page.png" "data:text/html,<body style=\"margin:0;background:red\"><h1>page</h1>" > /dev/null 2>&1
                magick page.png -format "%[fx:mean.r>0.9 && mean.g<0.1 ? 1 : 0]" info: | grep -qx 1 && echo "firefox: red page.png"
                xvfb-run -a magick import -window root screen.png && magick identify -format "xvfb: %wx%h screen.png\n" screen.png
                # the PHP tools, on a class and its test, with its coverage
                need php composer phpunit phpcs phpcbf php-cs-fixer phpstan
                php --version | head -n1
                composer --version 2> /dev/null
                mkdir src tests
                printf "%s\n" "<?php" "" "namespace App;" "" "final class Sum" "{" "    public function add(int \$a, int \$b): int" "    {" "        return \$a + \$b;" "    }" "}" > src/Sum.php
                printf "%s\n" "<?php" "require __DIR__ . \"/../src/Sum.php\";" "final class SumTest extends PHPUnit\\Framework\\TestCase {" "public function testAdd(): void { \$this->assertSame(5, (new App\\Sum())->add(2, 3)); } }" > tests/SumTest.php
                phpunit --coverage-text --coverage-filter src tests | grep -E "OK|Lines: +100" | head -n2
                phpunit --coverage-text --coverage-filter src tests > /dev/null
                phpcs --standard=PSR12 src && echo "$(phpcs --version | cut -d" " -f1-3): clean"
                phpcs -i | grep -o "WordPress-Core"
                phpstan analyse --no-progress --no-ansi --level=max src 2> /dev/null | grep "No errors"
                php-cs-fixer check --rules=@PSR12 src > /dev/null 2>&1 && echo "PHP CS Fixer: clean"
            '
            ;;
        blender-alpine|blender-debian)
            RUN="exec"
            CHECK='
                need blender ffmpeg
                blender -b --factory-startup --python-expr "import bpy; print(\"BPY\", bpy.app.version_string)" | grep BPY
                ffmpeg -hide_banner -version | head -n1
            '
            if [ "$1" = blender-alpine ]; then
                CHECK+='need xterm
                python3 -c "import bpy, numpy, pytest; print(\"bpy, numpy and pytest\", pytest.__version__)"
                blender -b --factory-startup --python-exit-code 1 --python-expr "
import bpy
assert \"libmimalloc\" in open(\"/proc/self/maps\").read(), \"mimalloc is not loaded\"
bpy.ops.wm.ply_export(filepath=\"$PWD/out.ply\")
" > /dev/null
                test -s out.ply && echo "mimalloc is loaded, exported out.ply"'
            fi
            if [ "$1" = blender-debian ]; then
                # AVIF needs a libheif encoder plugin, which Debian packages separately
                CHECK+='blender -b --factory-startup --python-exit-code 1 --python-expr "import numpy, pytest; print(\"PYTEST\", pytest.__version__)" | grep PYTEST
                blender -b --factory-startup --python-exit-code 1 --python-expr "
import bpy
scene = bpy.context.scene
scene.render.resolution_x = scene.render.resolution_y = 16
scene.render.image_settings.file_format = \"AVIF\"
scene.render.filepath = \"$PWD/out.avif\"
bpy.ops.render.render(write_still=True)
" > /dev/null 2>&1
                test -s out.avif && echo "rendered out.avif"'
            fi
            # an extension built by Blender itself, as for extensions.blender.org
            CHECK+='
                need curl zip unzip xmllint
                mkdir ext
                printf "%s\n" "schema_version = \"1.0.0\"" "id = \"smoke\"" "version = \"1.0.0\"" "name = \"Smoke\"" "tagline = \"Smoke test\"" "maintainer = \"smoke\"" "type = \"add-on\"" "blender_version_min = \"4.2.0\"" "license = [\"SPDX:MIT\"]" > ext/blender_manifest.toml
                printf "def register():\n    pass\n\n\ndef unregister():\n    pass\n" > ext/__init__.py
                blender -b --factory-startup --command extension build --source-dir ext --output-dir . > /dev/null
                unzip -l smoke-1.0.0.zip | grep -q blender_manifest.toml && echo "built the extension smoke-1.0.0.zip"'
            ;;
        gimp-alpine|gimp-debian)
            RUN="exec"
            # a picture painted through the Python API, as PNG and as AVIF
            CHECK='
                need gimp-console gs python3 bash
                gimp-console --version
                printf "%s\n" "from gi.repository import Gimp, Gio" \
                    "image = Gimp.Image.new(16, 16, Gimp.ImageBaseType.RGB)" \
                    "image.insert_layer(Gimp.Layer.new(image, \"red\", 16, 16, Gimp.ImageType.RGB_IMAGE, 100, Gimp.LayerMode.NORMAL), None, 0)" \
                    "for name in (\"out.png\", \"out.avif\"): Gimp.file_save(Gimp.RunMode.NONINTERACTIVE, image, Gio.File.new_for_path(\"$PWD/\" + name), None)" > paint.py
                gimp-console -i -d -f -s -n -c --batch-interpreter=python-fu-eval -b - --quit < paint.py > /dev/null 2>&1
                test -s out.png && test -s out.avif && echo "painted out.png and out.avif"
                python3 -c "import PIL, gi, pytest; print(\"Pillow\", PIL.__version__)"
            '
            ;;
        libreoffice-alpine|libreoffice-debian)
            RUN="exec"
            # one page with a font of the image, embedded and not replaced
            CHECK='
                need soffice pdfinfo pdffonts fc-list python3 bash
                soffice --version
                printf "<html><body><p style=\"font-family: TeX Gyre Heros\">smoke</p></body></html>" > in.html
                soffice --headless --convert-to pdf:writer_web_pdf_Export in.html > /dev/null 2>&1
                pdfinfo in.pdf | grep "Pages: *1"
                pdffonts in.pdf | grep -o TeXGyreHeros-Regular
                for font in "C059" "DejaVu Sans Mono" "Lato" "Liberation Sans Narrow" "Nimbus Sans" "Noto Sans Mono" "Quicksand" "Tuffy"; do
                    fc-list "$font" | grep -q . || { echo "missing font: $font"; exit 1; }
                done
                python3 -c "import PIL, pytest; print(\"Pillow\", PIL.__version__)"
            '
            # Python UNO, and an extension packed, checked and installed, as for
            # extensions.libreoffice.org
            CHECK+='need curl zip unzip xmllint unopkg
                python3 -c "import uno; print(\"UNO\", uno.getComponentContext() is not None)"
                mkdir -p ext/META-INF
                printf "<?xml version=\"1.0\"?><description xmlns=\"http://openoffice.org/extensions/description/2006\"><identifier value=\"smoke.test\"/><version value=\"1.0.0\"/></description>\n" > ext/description.xml
                printf "<?xml version=\"1.0\"?><manifest:manifest xmlns:manifest=\"http://openoffice.org/2001/manifest\"/>\n" > ext/META-INF/manifest.xml
                xmllint --noout ext/description.xml ext/META-INF/manifest.xml
                (cd ext && zip -qr ../smoke.oxt .)
                HOME="$PWD" unopkg add -s smoke.oxt && HOME="$PWD" unopkg list 2> /dev/null | grep -q smoke.test && echo "installed the extension smoke.oxt"'
            # packages for documents: formulas, dictionaries, xlsx and PDF from Python
            CHECK+='
                need qpdf
                python3 -c "import cryptography, lxml, pypdf, xdist, xlsxwriter; print(\"document packages ok\")"
                if [ -f /etc/debian_version ]; then
                    python3 -c "import docx, odf, openpyxl, scriptforge; print(\"Debian document packages ok\")"
                fi
                qpdf --check in.pdf > /dev/null && echo "qpdf ok"
                test -e /usr/lib/libreoffice/program/libsmlo.so && echo "Math ok"
                test -s /usr/share/hunspell/en_US.dic && ls /usr/share/hyphen/hyph_en_US.dic > /dev/null && echo "dictionaries ok"'
            ;;
        node-alpine|node-debian)
            RUN="exec"
            CHECK='
                need node npm corepack git
                node -e "console.log(\"node\", process.version)"
                echo "npm $(npm --version), corepack $(corepack --version)"
                git --version
            '
            ;;
        chromium-alpine|chromium-debian)
            RUN="exec"
            # a page that draws with WebGL, and a screenshot
            CHECK='
                need chromium node npm corepack git bash
                chromium --version
                chromium --headless --no-sandbox --use-angle=swiftshader --enable-unsafe-swiftshader --dump-dom "data:text/html,<p></p><script>document.body.append(\"webgl2 \" + (document.createElement(\"canvas\").getContext(\"webgl2\") ? \"ok\" : \"missing\"))</script>" 2> /dev/null | grep -o "webgl2 ok"
                chromium --headless --no-sandbox --screenshot=page.png "data:text/html,<h1>page</h1>" > /dev/null 2>&1
                test -s page.png && echo "took page.png"
            '
            ;;
        fluidsynth-alpine|fluidsynth-debian)
            RUN="exec"
            CHECK="
                need fluidsynth ffmpeg python3
                $MIDI
                sf=\${SOUNDFONT:-/usr/share/sounds/sf2/FluidR3_GM.sf2}
                fluidsynth -ni -F out.wav \"\$sf\" note.mid > /dev/null 2>&1
                test -s out.wav && echo 'rendered note.mid to out.wav'
                ffmpeg -hide_banner -loglevel error -i out.wav out.flac && test -s out.flac && echo 'encoded out.wav to out.flac'
                python3 -c 'import numpy; print(\"numpy\", numpy.__version__)'
            "
            if [ "$1" = fluidsynth-alpine ] || [ "$1" = fluidsynth-debian ]; then
                CHECK+="python3 -m pytest --version
python3 -c 'import mutagen, scipy.signal; print(\"mutagen and scipy ok\")'
ls /usr/lib/ladspa/*.so > /dev/null && echo 'LADSPA plugins ok'
"
            fi
            if [ "$1" = fluidsynth-debian ]; then
                CHECK+="python3 -c 'import aubio, mido, rtmidi, soundfile, soxr; print(\"aubio, mido, rtmidi, soundfile and soxr ok\")'"
            fi
            ;;
        godot-buildforlinux|godot-buildformac|godot-buildforwindows)
            RUN="string"
            case "$1" in
                *linux)   template=linux_release.x86_64;       tools="makesh.sh" ;;
                *mac)     template=macos.zip;                  tools="makedmg.sh xorriso" ;;
                *windows) template=windows_release_x86_64.exe; tools="zip" ;;
            esac
            CHECK="
                need godot $tools
                echo \"godot \$(godot --headless --version)\"
                ls \"\$XDG_DATA_HOME\"/godot/export_templates/*/$template
            "
            # a frame of an empty scene, which godot --headless can't draw
            if [ "$1" = godot-buildforlinux ]; then
                CHECK+='printf "config_version=5\n[application]\nrun/main_scene=\"res://main.tscn\"\n" > project.godot
                printf "[gd_scene format=3]\n[node name=\"Main\" type=\"Node\"]\n" > main.tscn
                xvfb-run -a godot --audio-driver Dummy --rendering-driver opengl3 --write-movie frame.png --quit-after 2 > /dev/null 2>&1
                test -s frame00000000.png
                echo "rendered a frame on a virtual display"'
            fi
            ;;
        heaps-buildforlinux|heaps-buildformac|heaps-buildforwindows)
            RUN="bypass"
            CHECK="
                need haxe haxelib neko bundle.sh
                echo \"haxe \$(haxe --version)\"
                $HAXE_MAIN
                haxe --main Main --hl main.hl && test -s main.hl && echo 'compiled Main.hx to main.hl'
            "
            case "$1" in
                *linux)   CHECK+='need hl makesh.sh; hl main.hl | grep "smoke ok"
                    # a library packed and installed as haxelib.org takes it
                    need curl zip unzip
                    mkdir -p lib/src && cp Main.hx lib/src/
                    printf "%s" "{\"name\": \"smoke\", \"license\": \"MIT\", \"version\": \"1.0.0\", \"classPath\": \"src\", \"contributors\": [\"smoke\"], \"releasenote\": \"smoke\"}" > lib/haxelib.json
                    (cd lib && zip -qr ../smoke.zip .)
                    haxelib newrepo > /dev/null && haxelib install smoke.zip --always > /dev/null && haxelib path smoke | grep -q "src/" && echo "installed the library smoke.zip"' ;;
                *mac)     CHECK+='need makedmg.sh xorriso zip; ls "$HASHLINK_MACOS/hl"' ;;
                *windows) CHECK+='need makeexe.sh makensis x86_64-w64-mingw32-gcc; ls "$HASHLINK_WIN64/hl.exe"; x86_64-w64-mingw32-gcc --version | head -n1' ;;
            esac
            ;;
        image-spinner)
            RUN="string"
            CHECK='
                need abuild abuild-keygen git grub-mkimage mcopy mksquashfs rsync xorriso
                # syslinux, with isohybrid, exists only for x86
                if [ "$(uname -m)" = x86_64 ]; then need isohybrid; fi
                id -nG | grep -qw abuild && echo "user is in the abuild group"
                xorriso -version 2>&1 | head -n1
            '
            ;;
        inkscape-alpine|inkscape-debian)
            RUN="exec"
            CHECK="
                need inkscape convert gs fig2dev rsvg-convert aspell ruby
                inkscape --version 2> /dev/null
                $SVG
                inkscape in.svg -o out.png 2> /dev/null && test -s out.png && echo 'exported in.svg to out.png'
                # extensions are actions only with a display; red becomes gray
                xvfb-run -a inkscape in.svg --actions='select-all;org.inkscape.color.grayscale.noprefs;export-filename:gray.svg;export-do' > /dev/null 2>&1
                grep -q '#4c4c4c' gray.svg
                echo 'ran an extension on a virtual display'
                python3 -c 'import lxml, numpy, scour, gi; print(\"python extension modules ok\")'
            "
            # inkex outside Inkscape, as the tests of extensions import it
            CHECK+="need curl zip unzip xmllint
                python3 -c 'import inkex, pytest; print(\"inkex\", inkex.__version__)'
                xmllint --noout /usr/share/inkscape/extensions/color_grayscale.inx && echo 'validated an .inx'"
            # packages for drawings: smaller PNG, PDF tools, tracing, geometry and codes from Python
            CHECK+='
                need optipng pngquant potrace pdffonts qpdf xsltproc
                python3 -c "import cairosvg, pyclipper, pypdf, qrcode, shapely, svg.path, xdist; print(\"drawing packages ok\")"
                if [ -f /etc/debian_version ]; then
                    python3 -c "import reportlab, svgelements, svglib, svgwrite; print(\"Debian drawing packages ok\")"
                else
                    need typst
                    python3 -c "import appdirs, brotli, fontTools, pathops; print(\"Alpine drawing packages ok\")"
                fi
                optipng -quiet -out small.png out.png && test -s small.png && echo "optipng ok"
                inkscape in.svg -o in.pdf 2> /dev/null && qpdf --check in.pdf > /dev/null && echo "qpdf ok"
                fc-match Arial | grep -Eq "Liberation|Nimbus" && echo "font for Arial ok"'
            ;;
        wine-alpine|wine-debian)
            RUN="exec"
            CHECK='
                need wine wineserver xvfb-run
                wine --version
                # Notepad stays open until it is closed; without a display it exits at once
                export WINEDLLOVERRIDES="mscoree,mshtml=" WINEDEBUG=-all
                status=0
                xvfb-run -a sh -c "wineboot --init; timeout 10 wine notepad" > /dev/null 2>&1 || status=$?
                # 124 from the timeout of Debian, 143 from the one of Alpine
                case "$status" in 124|143) ;; *) echo "notepad exited with $status"; exit 1 ;; esac
                echo "opened Notepad on a virtual display"
            '
            ;;
        x11-alpine|x11-debian)
            RUN="exec"
            CHECK='
                need xterm
                xterm -version
                xvfb-run -a xterm -e touch opened
                test -e opened
                echo "opened xterm on a virtual display"
            '
            ;;
        *)
            return 1
            ;;
    esac
    # the images with a virtual display take PNG screenshots of it
    case "$1" in
        blender-*|gimp-*|godot-buildforlinux|heaps-buildforlinux|inkscape-*|libreoffice-*|wine-*|x11-*)
            CHECK+='
                need xvfb-run import identify
                xvfb-run -a -s "-screen 0 320x240x24" import -window root shot.png
                identify -format "%m %wx%h" shot.png | grep -q "PNG 320x240"
                echo "took shot.png of a virtual display"
            '
            ;;
    esac
    # and from Python with Pillow; on Debian PyVirtualDisplay can start the display
    case "$1" in
        actions-*|blender-*|gimp-*|godot-buildforlinux|heaps-buildforlinux|inkscape-*|libreoffice-*|wine-*|x11-*)
            CHECK+='
                xvfb-run -a -s "-screen 0 320x240x24" python3 -c "from PIL import ImageGrab; ImageGrab.grab().save(\"pillow.png\"); assert ImageGrab.grab().size == (320, 240)"
                if [ -f /etc/debian_version ]; then
                    python3 -c "
from PIL import ImageGrab
from pyvirtualdisplay import Display
with Display(size=(320, 240)) as d:
    assert ImageGrab.grab(xdisplay=\":%s\" % d.display).size == (320, 240)
"
                fi
                echo "took pillow.png of a virtual display"
            '
            ;;
    esac
    # the Alpine images have gcompat, for binaries built with glibc
    CHECK+='
                if [ -f /etc/alpine-release ]; then apk info -e gcompat; fi
            '
    # every image lints shell scripts, and the images with Python lint Python
    CHECK+='
                need shellcheck
                printf "#!/bin/sh\necho \"\$1\"\n" > lint.sh
                shellcheck lint.sh && echo "shellcheck $(shellcheck --version | sed -n "s/^version: //p"): lint.sh is clean"
            '
    case "$1" in
        blender-*|fluidsynth-*|gimp-*|inkscape-*|libreoffice-*)
            CHECK+='
                need ruff
                printf "print(\"lint\")\n" > lint.py
                ruff check --no-cache --quiet lint.py && echo "$(ruff --version): lint.py is clean"
            '
            ;;
    esac
}
# kcov-skip-end

mapfile -t DIRS < <(find . -name Dockerfile -not -path './.git/*' -exec dirname {} \; | sed 's/^\.\///' | sort)

declare -A KNOWN
for dir in "${DIRS[@]}"; do
    KNOWN[${dir//\//-}]=$dir
done

if [ "$#" -gt 0 ]; then
    IMAGES=("$@")
else
    IMAGES=("${DIRS[@]//\//-}")
fi

PASSED=()
FAILED=()

for image in "${IMAGES[@]}"; do

    tag="aljazmc/$image"
    echo "==> $image"

    if [ -z "${KNOWN[$image]:-}" ]; then
        echo "    no directory with a Dockerfile for this image"
        FAILED+=("$image")
        continue
    fi

    if ! smoke "$image"; then
        echo "    no smoke test defined for this image, add one to smoke() in $0"
        FAILED+=("$image")
        continue
    fi

    if [ "$BUILD" = 1 ]; then
        echo "    building ${KNOWN[$image]}"
        if ! docker build -t "$tag" "${KNOWN[$image]}" > "$LOG" 2>&1; then
            tail -n 30 "$LOG" | sed 's/^/    | /'
            echo "    FAIL: build failed"
            FAILED+=("$image")
            continue
        fi
    fi

    case "$RUN" in
        exec)   cmd=(docker run --rm "$tag" sh -c "$PRELUDE$CHECK") ;;
        string) cmd=(docker run --rm "$tag" "$PRELUDE$CHECK") ;;
        bypass) cmd=(docker run --rm --entrypoint sh "$tag" -c "$PRELUDE$CHECK") ;;
    esac

    if "${cmd[@]}" > "$LOG" 2>&1; then
        sed 's/^/    | /' "$LOG"
        echo "    PASS"
        PASSED+=("$image")
    else
        sed 's/^/    | /' "$LOG"
        echo "    FAIL"
        FAILED+=("$image")
    fi

done

echo
echo "${#PASSED[@]} passed, ${#FAILED[@]} failed"
if [ "${#FAILED[@]}" -gt 0 ]; then
    printf '  failed: %s\n' "${FAILED[@]}"
    exit 1
fi
