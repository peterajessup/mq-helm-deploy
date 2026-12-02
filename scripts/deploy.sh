#!/bin/bash
# Installs or upgrades the queue manager chart. Replaces scripts/deploy.sh from
# the original repository (which deleted and recreated every object with oc).
#
# Usage: ./scripts/deploy.sh [namespace] [extra helm args...]
#   e.g. ./scripts/deploy.sh mq --set version=9.3.3.0-r1

set -e

# allow this script to be run from other locations
cd -- "$(dirname "${BASH_SOURCE[0]}")/.."

NAMESPACE="${1:-mq}"
[ $# -gt 0 ] && shift
RELEASE="mq2"

helm upgrade --install "$RELEASE" ./charts/mq-is2-qm \
  --namespace "$NAMESPACE" --create-namespace \
  --wait --timeout 10m \
  "$@"
