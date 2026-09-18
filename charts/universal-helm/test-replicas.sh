#!/bin/bash
# Test that replicas: 0, missing, and 2 are handled correctly.
# Usage: ./test-replicas.sh [helm-binary]
# Requires helm to render templates.

HELM="${1:-helm}"
CHART_DIR="$(cd "$(dirname "$0")/.." && pwd)"
VALUES_FILE="$(dirname "$0")/test-values.yaml"

if ! command -v "$HELM" &>/dev/null; then
    echo "SKIP: helm not found at $HELM"
    exit 0
fi

set -euo pipefail

echo "=== Testing missing replicas defaults to 1 ==="
$HELM template test "$CHART_DIR" --values "$VALUES_FILE" 2>/dev/null | \
    grep -A2 "name: test-dep-missing-replicas" | \
    grep -q "replicas: 1" && echo "PASS: missing → 1" || echo "FAIL: missing should be 1"

$HELM template test "$CHART_DIR" --values "$VALUES_FILE" 2>/dev/null | \
    grep -A2 "name: test-sts-missing-replicas" | \
    grep -q "replicas: 1" && echo "PASS: missing → 1" || echo "FAIL: missing should be 1"

echo "=== Testing replicas: 0 stays 0 ==="
$HELM template test "$CHART_DIR" --values "$VALUES_FILE" 2>/dev/null | \
    grep -A2 "name: test-dep-zero-replicas" | \
    grep -q "replicas: 0" && echo "PASS: 0 → 0" || echo "FAIL: 0 should stay 0"

$HELM template test "$CHART_DIR" --values "$VALUES_FILE" 2>/dev/null | \
    grep -A2 "name: test-sts-zero-replicas" | \
    grep -q "replicas: 0" && echo "PASS: 0 → 0" || echo "FAIL: 0 should stay 0"

echo "=== Testing replicas: 2 stays 2 ==="
$HELM template test "$CHART_DIR" --values "$VALUES_FILE" 2>/dev/null | \
    grep -A2 "name: test-dep-two-replicas" | \
    grep -q "replicas: 2" && echo "PASS: 2 → 2" || echo "FAIL: 2 should stay 2"

$HELM template test "$CHART_DIR" --values "$VALUES_FILE" 2>/dev/null | \
    grep -A2 "name: test-sts-two-replicas" | \
    grep -q "replicas: 2" && echo "PASS: 2 → 2" || echo "FAIL: 2 should stay 2"
