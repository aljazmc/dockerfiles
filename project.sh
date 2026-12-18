#!/bin/bash

## the repository: the directory of this script, or DOCKERFILES_DIR, which
## the tests set to run it on a throwaway directory
cd "${DOCKERFILES_DIR:-$(dirname "$0")}" || exit 1

## every directory containing a Dockerfile, e.g. "godot/buildforlinux"
DIRS=$(find . -name Dockerfile -not -path './.git/*' -exec dirname {} \; | sed 's/^\.\///' | sort)

## the Trivy image of scan and lint, pinned
TRIVY=aquasec/trivy:0.77.0

## the image of coverage, pinned by tag and digest: Debian 13, where
## tests/coverage.sh installs kcov from the packages of Debian
KCOV=aljazmc/actions-debian:13.8-20261217@sha256:91ad6b7a05bdec457efd910062f76071c778b6ca05c528c89f5e64abe331dc9e

## image name is the directory path with "/" replaced by "-"
image_name() {
    echo "${1//\//-}"
}

## directory of an image, e.g. "godot/buildforlinux" for godot-buildforlinux;
## prints nothing for an unknown image
image_dir() {
    local dir
    for dir in $DIRS; do
        [ "$(image_name "$dir")" = "$1" ] && echo "$dir"
    done
}

## version of the software the image is named after, read from the built
## image, e.g. "5.2.3" for blender-alpine; prints nothing if it can't tell
version() {
    # shellcheck disable=SC2016 # heaps-*: expanded inside the container
    case "$1" in
        actions-alpine)  cmd='cat /etc/alpine-release' ;;
        actions-debian)  cmd='cat /etc/debian_version' ;;
        blender-*)       cmd='blender --version' ;;
        chromium-*)      cmd='chromium --version' ;;
        fluidsynth-*)    cmd='fluidsynth --version' ;;
        gimp-*)          cmd='gimp-console --version' ;;
        godot-*)         cmd='godot --headless --version' ;;
        heaps-*)         cmd='echo "$HEAPS_VERSION"' ;;
        image-spinner)   cmd='cat /etc/alpine-release' ;;
        inkscape-*)      cmd='inkscape --version' ;;
        libreoffice-*)   cmd='soffice --version' ;;
        node-*)          cmd='node --version | sed "s/v//g"' ;;
        wine-*)          cmd='wine --version' ;;
        x11-*)           cmd='apk list -I libx11 || dpkg-query -W libx11-6' ;;
        *)               return ;;
    esac
    docker run --rm --entrypoint sh "aljazmc/$1" -c "$cmd" 2> /dev/null |
        grep -oE '[0-9]+(\.[0-9]+)+' | head -n1
}

## the platforms an image is built for, e.g. "linux/amd64" for
## heaps-buildforlinux: the "# platforms:" line of its Dockerfile, for an image
## whose software exists for one of them only; both without one
platforms() {
    local line
    line=$(sed -n 's/^# platforms: *//p' "$1/Dockerfile" | head -n1)
    echo "${line:-linux/amd64,linux/arm64}"
}

## the generated files: the reports of scan and coverage and, as .gitignore
## ignores them, what trying out an image leaves in its directory; then every
## local aljazmc/* image
clean() {

rm -rf sbom coverage
if [ -n "$DIRS" ] && git rev-parse --is-inside-work-tree > /dev/null 2>&1; then
    # shellcheck disable=SC2086 # one path per directory
    git clean -fdXq -- $DIRS
fi

for dir in $DIRS; do

    image=$(image_name "$dir")

    docker image ls "aljazmc/$image" -q | sort -u | xargs -r docker rmi -f > /dev/null

done

}

## images whose directory has changes between two commits, one per line,
## e.g. "./project.sh changed main HEAD" or, in CI, the commit before a push
## and the one pushed; without arguments, the last commit. When the base is
## missing or isn't a commit (the zeros of a new branch, or a commit a force
## push removed), it compares with the commit before the head instead.
changed() {

local base=${1:-HEAD^} head=${2:-HEAD} dir

if ! git rev-parse -q --verify "$base^{commit}" > /dev/null; then
    echo "$base is not a commit, comparing $head with its parent" >&2
    base="$head^"
fi

for dir in $DIRS; do
    if ! git diff --quiet "$base" "$head" -- "$dir/"; then
        image_name "$dir"
    fi
done

}

## build, smoke-test, tag and push every image, or only the images given,
## e.g. "./project.sh publish x11-alpine"; CI runs it for one image per job
publish() {

local images=() image dir platform tag tags date
failed=()

if [ "$#" -gt 0 ]; then
    images=("$@")
else
    for dir in $DIRS; do images+=("$(image_name "$dir")"); done
fi

## multiarch dependencies
docker run --privileged --rm tonistiigi/binfmt --install all

## build date (UTC), the same for every image of this run, e.g. "20261122"
date=$(date -u +%Y%m%d)

for image in "${images[@]}"; do

    dir=$(image_dir "$image")
    [ -z "$dir" ] || platform=$(platforms "$dir")

    ## only push images that build and pass their smoke test; the native
    ## build is loaded, so the smoke test checks it and not an older image
    ## from Docker Hub, whatever the builder keeps a multiarch build in
    if [ -z "$dir" ]; then
        echo "aljazmc/$image: no directory with a Dockerfile, not pushing"
        failed+=("$image")
        continue
    elif ! (cd "$dir" && docker buildx build --platform "$platform" -t "aljazmc/$image" . ); then
        echo "aljazmc/$image: build failed, not pushing"
        failed+=("$image")
    elif ! (cd "$dir" && docker buildx build --load -t "aljazmc/$image" . ); then
        echo "aljazmc/$image: loading the build failed, not pushing"
        failed+=("$image")
    elif ! tests/smoke_test.sh --no-build "$image"; then
        echo "aljazmc/$image: smoke test failed, not pushing"
        failed+=("$image")
    else
        tags=(-t "aljazmc/$image:latest")
        tag=$(version "$image")
        if [ -n "$tag" ]; then
            ## e.g. "5.2.4-20261122", a tag that always points to this build
            tags+=(-t "aljazmc/$image:$tag" -t "aljazmc/$image:$tag-$date")
        else
            tags+=(-t "aljazmc/$image:$date")
        fi
        ## same build as above, from the cache, pushed with all its tags
        if ! (cd "$dir" && docker buildx build --platform "$platform" --push "${tags[@]}" .); then
            echo "aljazmc/$image: push failed"
            failed+=("$image")
        fi
    fi

    docker image ls "aljazmc/$image" -q | sort -u | xargs -r docker rmi -f
done

if [ "${#failed[@]}" -gt 0 ]; then
    echo "not pushed: ${failed[*]}"
    exit 1
fi

}

## write an SBOM of every image (or of the given images, e.g. "x11-alpine") to
## sbom/<image>.cdx.json and list its HIGH and CRITICAL vulnerabilities, using
## the Trivy image, so nothing has to be installed; scans the local image, or
## pulls it from Docker Hub if it isn't there
##
##   SEVERITY=CRITICAL ./project.sh scan       only list CRITICAL vulnerabilities
##   IGNORE_UNFIXED=1 ./project.sh scan        skip vulnerabilities without a fix
##   FAIL_ON=CRITICAL ./project.sh scan        list HIGH and CRITICAL ones, but
##                                             exit 1 only for CRITICAL ones
scan() {

SEVERITY=${SEVERITY:-HIGH,CRITICAL}
FAIL_ON=${FAIL_ON:-$SEVERITY}
unfixed=()
[ -n "${IGNORE_UNFIXED:-}" ] && unfixed=(--ignore-unfixed)
CACHE=${XDG_CACHE_HOME:-$HOME/.cache}/trivy
mkdir -p sbom "$CACHE"

if [ "$#" -gt 0 ]; then
    images=("$@")
else
    mapfile -t images < <(for dir in $DIRS; do image_name "$dir"; done)
fi

trivy() {
    docker run --rm \
        --user "$(id -u):$(id -g)" \
        --group-add "$(stat -c %g /var/run/docker.sock)" \
        -v /var/run/docker.sock:/var/run/docker.sock \
        -v "$CACHE:/cache" \
        -v "$PWD/sbom:/sbom" \
        "$TRIVY" --cache-dir /cache --quiet "$@"
}

failed=()
vulnerable=()

for image in "${images[@]}"; do

    echo "==> aljazmc/$image"

    if ! trivy image --format cyclonedx --output "/sbom/$image.cdx.json" "aljazmc/$image"; then
        echo "aljazmc/$image: SBOM failed"
        failed+=("$image")
        continue
    fi
    echo "SBOM: sbom/$image.cdx.json"

    if [ "$FAIL_ON" = "$SEVERITY" ]; then
        trivy sbom --scanners vuln --severity "$SEVERITY" "${unfixed[@]}" --exit-code 1 "/sbom/$image.cdx.json" ||
            vulnerable+=("$image")
    else
        ## list at SEVERITY, then check the same SBOM again at FAIL_ON
        trivy sbom --scanners vuln --severity "$SEVERITY" "${unfixed[@]}" "/sbom/$image.cdx.json"
        trivy sbom --scanners vuln --severity "$FAIL_ON" "${unfixed[@]}" --exit-code 1 "/sbom/$image.cdx.json" > /dev/null ||
            vulnerable+=("$image")
    fi

done

[ "${#vulnerable[@]}" -gt 0 ] && echo "$FAIL_ON vulnerabilities in: ${vulnerable[*]}"
[ "${#failed[@]}" -gt 0 ] && echo "not scanned: ${failed[*]}"
[ "${#vulnerable[@]}" -eq 0 ] && [ "${#failed[@]}" -eq 0 ]

}

## check every Dockerfile for misconfigurations with Trivy, such as sudo in a
## RUN or apt-get without -y; needs no image, so it is quick; exits 1 if any
## Dockerfile has a finding of the selected severity
##
##   SEVERITY=LOW,MEDIUM,HIGH,CRITICAL ./project.sh lint    list every finding
lint() {

local cache=${XDG_CACHE_HOME:-$HOME/.cache}/trivy
mkdir -p "$cache"

docker run --rm \
    --user "$(id -u):$(id -g)" \
    -v "$cache:/cache" \
    -v "$PWD:/src:ro" \
    "$TRIVY" --cache-dir /cache --quiet \
    config --severity "${SEVERITY:-HIGH,CRITICAL}" --exit-code 1 /src

}

## release notes in Markdown for the commits between base and head: the
## message of head when it is an annotated tag, the images that changed, and
## the conventional commits as features, fixes, documentation and other
## changes; without a base, since the tag before head, or from the start
##
##   ./project.sh notes                        since the last tag
##   ./project.sh notes "" v2026.11.28         what CI writes for that tag
notes() {

local base=${1:-} head=${2:-HEAD} range line type scope breaking subject summary
local -A sections=()

if [ -z "$base" ]; then
    base=$(git describe --tags --abbrev=0 "$head^" 2> /dev/null)
fi
range=$head
[ -n "$base" ] && range="$base..$head"

## the summary written into an annotated tag
if [ "$(git cat-file -t "$head" 2> /dev/null)" = tag ]; then
    summary=$(git tag -l --format='%(contents)' "$head" | sed -e '/^-----BEGIN PGP/,$d')
    printf '%s\n\n' "$summary"
fi

echo "## Images"
echo
# shellcheck disable=SC2016 # the backticks are Markdown, not a command
if [ -n "$base" ]; then
    changed "$base" "$head" 2> /dev/null
else
    for dir in $DIRS; do image_name "$dir"; done
fi | sed 's|.*|- `aljazmc/&`|' | grep . || echo "No image changed."

while read -r line; do
    if [[ "$line" =~ ^([0-9a-f]+)\ ([a-z]+)(\(([^\)]+)\))?(!)?:\ (.*)$ ]]; then
        type=${BASH_REMATCH[2]} scope=${BASH_REMATCH[4]}
        breaking=${BASH_REMATCH[5]} subject=${BASH_REMATCH[6]}
    else
        type=other scope="" breaking="" subject=${line#* }
    fi
    [ -n "$scope" ] && subject="**$scope:** $subject"
    [ -n "$breaking" ] && subject="$subject (breaking)"
    case "$type" in
        feat) type=Features ;;
        fix) type=Fixes ;;
        docs) type=Documentation ;;
        *) type="Other changes" ;;
    esac
    sections[$type]+="- $subject (${line%% *})"$'\n'
done < <(git log --no-merges --reverse --format='%h %s' "$range")

for type in Features Fixes Documentation "Other changes"; do
    [ -n "${sections[$type]:-}" ] || continue
    echo
    echo "## $type"
    echo
    printf '%s' "${sections[$type]}"
done

}

## how much of project.sh and tests/smoke_test.sh the tests that need no
## images run, measured with kcov in aljazmc/actions-debian, so nothing has to
## be installed; writes the report to coverage/index.html and prints a summary,
## and exits 1 if a test fails; see tests/coverage.sh
coverage() {

local summary=()
mkdir -p coverage
## in GitHub Actions, the table goes to the job summary too
if [ -n "${GITHUB_STEP_SUMMARY:-}" ]; then
    summary=(-v "$GITHUB_STEP_SUMMARY:/summary.md" -e GITHUB_STEP_SUMMARY=/summary.md)
fi

docker run --rm \
    -v "$PWD:/src:ro" \
    -v "$PWD/coverage:/coverage" \
    -e REPORT=coverage/index.html \
    -e OWNER="$(id -u):$(id -g)" \
    "${summary[@]}" \
    -w /src \
    --user root \
    --entrypoint bash \
    "$KCOV" tests/coverage.sh --in-container /coverage

}

## only the commands, not the helpers such as version or image_name
case "${1:-}" in
    changed|clean|coverage|lint|notes|publish|scan) "$@" ;;
    *)
        echo "Usage: $0 {changed [base [head]]|clean|coverage|lint|notes [base [head]]|publish [image...]|scan [image...]}"
        exit 1
        ;;
esac
