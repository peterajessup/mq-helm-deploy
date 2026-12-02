#!/bin/bash
# Removes the queue manager and everything the chart created.
# Usage: ./scripts/undeploy.sh [namespace]
#
# The queue manager's PersistentVolumeClaim (data-mq2-ibm-mq-0) is created by the
# operator, not by Helm, so it is kept. Delete it yourself for a clean slate:
#   oc delete pvc data-mq2-ibm-mq-0 -n <namespace>

set -e
NAMESPACE="${1:-mq}"

helm uninstall mq2 --namespace "$NAMESPACE"
