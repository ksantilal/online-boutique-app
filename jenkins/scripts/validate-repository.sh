#!/bin/bash

set -euo pipefail

echo "========================================"
echo " Online Boutique Repository Validation"
echo "========================================"

required_services=(
  adservice
  cartservice
  checkoutservice
  currencyservice
  emailservice
  frontend
  loadgenerator
  paymentservice
  productcatalogservice
  recommendationservice
  shippingservice
)

echo
echo "Checking microservice directories..."

for service in "${required_services[@]}"; do

  if [ ! -d "src/${service}" ]; then
    echo "ERROR: Missing service directory: src/${service}"
    exit 1
  fi

  echo "FOUND: ${service}"

done

echo
echo "Checking release Kubernetes manifest..."

if [ ! -f "release/kubernetes-manifests.yaml" ]; then
  echo "ERROR: release/kubernetes-manifests.yaml not found"
  exit 1
fi

echo "FOUND: release/kubernetes-manifests.yaml"

echo
echo "Discovering Dockerfiles..."

find src -type f -name Dockerfile | sort

DOCKERFILE_COUNT=$(find src -type f -name Dockerfile | wc -l)

echo
echo "Dockerfiles discovered: ${DOCKERFILE_COUNT}"

if [ "${DOCKERFILE_COUNT}" -lt 11 ]; then
  echo "ERROR: Expected Dockerfiles for the Online Boutique services"
  exit 1
fi

echo
echo "Repository validation completed successfully."
