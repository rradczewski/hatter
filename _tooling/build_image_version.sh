#!/bin/env bash

set -euo pipefail

# Fedora compose versions aren't always valid semver: nightly composes carry a
# non-numeric compose type ("45.20260928.n.0") and CoreOS adds a stream
# component ("44.20260913.3.2"). Slugify them into a major.minor.patch that
# trunkver accepts as a base version by dropping everything that isn't a digit
# and folding any component past the minor into the patch.
slugify_version() {
    local VERSION="$1"

    local -a PARTS
    IFS='.' read -r -a PARTS <<<"${VERSION//[^0-9.]/}"

    local PATCH=""
    local PART
    for PART in "${PARTS[@]:2}"; do
        PATCH+="$PART"
    done

    echo "$((10#0${PARTS[0]:-})).$((10#0${PARTS[1]:-})).$((10#0${PATCH}))"
}

build_image_version() {
    local BASE_IMAGE="$1"

    local BUILD_REF
    local SOURCE_REF

    local BASE_IMAGE_WITHOUT_TAG=${BASE_IMAGE//:*@/@}
    local BASE_VERSION
    BASE_VERSION=$(skopeo inspect \
        docker://${BASE_IMAGE_WITHOUT_TAG/} \
            --format "{{ index .Labels \"org.opencontainers.image.version\" }}")
    BASE_VERSION=$(slugify_version "$BASE_VERSION")

    set +u
    if [ ! -z "$GITHUB_SHA" ]; then
        BUILD_REF="$GITHUB_RUN_ID-$GITHUB_RUN_ATTEMPT"
        SOURCE_REF="g$GITHUB_SHA"
    else
        BUILD_REF="dev"
        SOURCE_REF="g$(git rev-parse --short HEAD)"
    fi
    set -u

    trunkver generate \
        --build-ref="$BUILD_REF" \
        --source-ref="$SOURCE_REF" \
        --prerelease "$BASE_VERSION"
}
