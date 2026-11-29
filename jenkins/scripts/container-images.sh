#!/bin/bash

set -euo pipefail

ACTION="${1:-}"
DOCKER_NAMESPACE="${2:-}"
IMAGE_TAG="${3:-}"

TARGET_PLATFORM="linux/amd64"

if [ -z "${ACTION}" ] || [ -z "${DOCKER_NAMESPACE}" ] || [ -z "${IMAGE_TAG}" ]; then
  echo "Usage:"
  echo "$0 <build|push|verify|cleanup> <docker-namespace> <image-tag>"
  exit 1
fi

SERVICES=(
  "adservice|src/adservice"
  "cartservice|src/cartservice/src"
  "checkoutservice|src/checkoutservice"
  "currencyservice|src/currencyservice"
  "emailservice|src/emailservice"
  "frontend|src/frontend"
  "loadgenerator|src/loadgenerator"
  "paymentservice|src/paymentservice"
  "productcatalogservice|src/productcatalogservice"
  "recommendationservice|src/recommendationservice"
  "shippingservice|src/shippingservice"
)

mkdir -p build

IMAGE_FILE="build/images.txt"

build_images() {

  : > "${IMAGE_FILE}"

  echo "========================================"
  echo " Building Online Boutique Images"
  echo "========================================"

  for entry in "${SERVICES[@]}"; do

    SERVICE="${entry%%|*}"
    CONTEXT="${entry#*|}"

    DOCKERFILE="${CONTEXT}/Dockerfile"

    if [ ! -f "${DOCKERFILE}" ]; then
      echo "ERROR: Dockerfile not found: ${DOCKERFILE}"
      exit 1
    fi

    IMAGE="${DOCKER_NAMESPACE}/${SERVICE}:${IMAGE_TAG}"

    echo
    echo "----------------------------------------"
    echo "Service : ${SERVICE}"
    echo "Context : ${CONTEXT}"
    echo "Image   : ${IMAGE}"
    echo "----------------------------------------"

    docker buildx build \
      --platform "${TARGET_PLATFORM}" \
      --load \
      --pull \
      -t "${IMAGE}" \
      "${CONTEXT}"

    echo "${IMAGE}" >> "${IMAGE_FILE}"

  done

  echo
  echo "All application images built successfully."

}

push_images() {

  if [ ! -s "${IMAGE_FILE}" ]; then
    echo "ERROR: ${IMAGE_FILE} does not exist or is empty."
    exit 1
  fi

  echo "========================================"
  echo " Publishing Images to Docker Hub"
  echo "========================================"

  while read -r IMAGE; do

    echo
    echo "Pushing ${IMAGE}"

    docker push "${IMAGE}"

  done < "${IMAGE_FILE}"

  echo
  echo "All images pushed successfully."

}

verify_images() {

  if [ ! -s "${IMAGE_FILE}" ]; then
    echo "ERROR: ${IMAGE_FILE} does not exist or is empty."
    exit 1
  fi

  echo "========================================"
  echo " Verifying Published Registry Images"
  echo "========================================"

  while read -r IMAGE; do

    echo
    echo "Verifying ${IMAGE}"

    docker buildx imagetools inspect "${IMAGE}" > /dev/null

    echo "PUBLISHED: ${IMAGE}"

  done < "${IMAGE_FILE}"

  echo
  echo "All Docker Hub images verified successfully."

}

cleanup_images() {

  if [ ! -s "${IMAGE_FILE}" ]; then
    exit 0
  fi

  echo "========================================"
  echo " Cleaning Local Application Image Tags"
  echo "========================================"

  while read -r IMAGE; do

    docker image rm "${IMAGE}" || true

  done < "${IMAGE_FILE}"

}

case "${ACTION}" in

  build)
    build_images
    ;;

  push)
    push_images
    ;;

  verify)
    verify_images
    ;;

  cleanup)
    cleanup_images
    ;;

  *)
    echo "ERROR: Unknown action: ${ACTION}"
    exit 1
    ;;

esac
