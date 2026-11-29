#!/bin/bash

set -euo pipefail

mkdir -p build

GIT_SHA=$(git rev-parse --short=8 HEAD)

BUILD_ID_VALUE="${BUILD_NUMBER:-local}"

IMAGE_TAG="${BUILD_ID_VALUE}-${GIT_SHA}"

cat > build/ci-metadata.env <<EOF
BUILD_NUMBER=${BUILD_ID_VALUE}
GIT_SHA=${GIT_SHA}
IMAGE_TAG=${IMAGE_TAG}
EOF

echo "========================================"
echo " CI Build Metadata"
echo "========================================"

cat build/ci-metadata.env
