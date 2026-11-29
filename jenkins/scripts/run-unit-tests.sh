#!/bin/bash

set -euo pipefail

echo "========================================"
echo " Online Boutique Unit Tests"
echo "========================================"

echo
echo "Discovering Go test directories..."

mapfile -t GO_TEST_DIRS < <(
  find src -type f -name '*_test.go' -printf '%h\n' | sort -u
)

for test_dir in "${GO_TEST_DIRS[@]}"; do

  echo
  echo "Running Go tests in ${test_dir}"

  docker run --rm \
    -v "$PWD:/workspace" \
    -w "/workspace/${test_dir}" \
    golang:1.25.6 \
    sh -c 'go test ./...'

done

echo
echo "Running Cart Service .NET tests..."

docker run --rm \
  -v "$PWD:/workspace" \
  -w /workspace/src/cartservice \
  mcr.microsoft.com/dotnet/sdk:10.0.100-noble \
  dotnet test tests/cartservice.tests.csproj \
  --configuration Release

echo
echo "Unit tests completed successfully."
