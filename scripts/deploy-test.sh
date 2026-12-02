#!/bin/bash
# Deploys the test subscriber and waits for it. Replaces scripts/deploy-test.sh.
# Usage: ./scripts/deploy-test.sh [namespace]

set -e
cd -- "$(dirname "${BASH_SOURCE[0]}")/.."

NAMESPACE="${1:-mq}"

helm upgrade mq2 ./charts/mq-is2-qm \
  --namespace "$NAMESPACE" --reuse-values --set test.enabled=true

oc wait -n "$NAMESPACE" pod --for=condition=Ready -l testTarget=mq2 --timeout=100s
oc wait -n "$NAMESPACE" pod --for=condition=Ready -l app=subscriber --timeout=100s
