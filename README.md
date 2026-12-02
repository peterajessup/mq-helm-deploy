# mq-is2-qm (Helm)

A Helm version of [peterajessup/mq-is2-qm](https://github.com/peterajessup/mq-is2-qm).
It creates an IBM MQ queue manager on OpenShift, using the IBM MQ Operator that
comes with IBM Cloud Pak for Integration, and replaces the `oc` commands in the
original repository's scripts with `helm install`.

## What it deploys

| Object | Name (defaults) | Replaces |
|---|---|---|
| `QueueManager` | `mq2` | `mqDeploy.yaml` |
| `ConfigMap` with MQSC and `mq.ini` | `mq2-mqsc` | `mqsc/mqsc.yaml` |
| `Route` (TLS passthrough) | `mq2route` | `mq2Route.yaml` |
| `Secret` (TLS key and certificate) | `mq2key` | `oc create secret tls mq2key ...` |
| `Secret` (trusted certificate) | `tls-trust` | `oc create secret generic tls-trust ...` |
| test `Pod` and `Service` (optional) | `subscriber`, `subscriber-service` | `test/*.yaml` |

The rendered `QueueManager`, `Route`, `ConfigMap`, `Service` and `Pod` were
compared with the original YAML files and are identical apart from the labels
that Helm adds. The namespace now comes from the Helm release (`-n mq`)
instead of being fixed in each file.

## Prerequisites

- OpenShift 4.1x with Cloud Pak for Integration and the IBM MQ Operator installed.
- `oc` and `helm` (v3) installed, and `oc login` done.
- A secret named `ibm-entitlement-key` in the target namespace. It holds the key
  for pulling MQ images from `cp.icr.io`:

  ```bash
  oc create namespace mq
  oc create secret docker-registry ibm-entitlement-key \
    --docker-username=cp --docker-password=<your entitlement key> \
    --docker-server=cp.icr.io -n mq
  ```
- The `ibmc-block-gold` storage class, or another one set with
  `--set queueManager.storage.class=<class>`.

## Deploy

```bash
./scripts/deploy.sh mq          # helm upgrade --install, waits for the release
```

Or run Helm directly:

```bash
helm upgrade --install mq2 ./charts/mq-is2-qm -n mq
```

Use `helm template mq2 ./charts/mq-is2-qm -n mq` to see the generated YAML
without deploying, and `helm lint ./charts/mq-is2-qm` to check the chart.

To deploy the test subscriber and wait for it (replaces `scripts/deploy-test.sh`):

```bash
./scripts/deploy-test.sh mq
```

Remove everything with `./scripts/undeploy.sh mq`. The queue manager's
`PersistentVolumeClaim` is created by the operator, so Helm does not remove it.
Delete it with `oc delete pvc data-mq2-ibm-mq-0 -n mq` for a clean slate.

## Configuration

The settings are in [`charts/mq-is2-qm/values.yaml`](charts/mq-is2-qm/values.yaml),
and each one is documented there. The ones you are most likely to change:

| Value | Default | Purpose |
|---|---|---|
| `version` | `9.3.3.0-r1` | MQ image version. It must be supported by the installed operator. |
| `license.license`, `license.use` | `L-YBXJ-ADJNSM`, `NonProduction` | License ID and usage. The ID must be valid for the chosen `version`. |
| `queueManager.name` | `QM1` | Queue manager name, used by clients. |
| `queueManager.storage.class`, `.size` | `ibmc-block-gold`, `10Gi` | Persistent storage. |
| `queueManager.availability.type` | `SingleInstance` | `NativeHA` is also supported by the operator. |
| `route.host` | `tls2.chl.mq.ibm.com` | Hostname clients use to reach the TLS channel. |
| `tls.createSecrets` | `true` | `false` if you create the two secrets yourself. |
| `test.enabled` | `false` | Deploy the test subscriber. |

Override values with `--set key=value` or `-f my-values.yaml`.

### Using your own certificates

The chart ships the sample certificates from the original repository in
[`charts/mq-is2-qm/files/tls/`](charts/mq-is2-qm/files/tls). Those private keys
are public in that repository, so use them for demos only. For real use, either:

- replace `qm.crt`, `qm.key` and `tls.crt` in that folder (the chart embeds them
  in the two secrets), or
- create the secrets yourself and install with `--set tls.createSecrets=false`:

  ```bash
  oc create secret tls mq2key --cert=qm.crt --key=qm.key -n mq
  oc create secret generic tls-trust --from-file=tls.crt -n mq
  ```

  This keeps private keys out of the chart and out of Helm's release history.

## Client

[`client/`](client) holds the sample CCDT (`wp1.json`) and keystore (`key.kdb`,
`key.sth`) from the original repository, unchanged. The CCDT's host name is
specific to the original cluster, so change it to the Route host for your cluster.

## Differences from the original repository

- `scripts/deploy.sh` used to delete and recreate everything, which lost the
  queue manager each time. `helm upgrade --install` updates it in place instead.
- Secrets are created by the chart from files, not by `oc create secret`.
- The CERTLABL in the `TLS2` channel is generated from `tls.keyLabel`, so it always
  matches the key label in the queue manager's keystore.
- The chart fails with a clear message if `license.accept` is not `true`.
- `scripts/get-mq-pod.sh` is not carried over. It polled for the pod name, and
  `--wait` on the Helm release does that job.

## Not verified

- No deployment was made. The chart passes `helm lint` and renders correctly, but
  it has not been installed on a cluster, so the operator has not checked it.
- `9.3.3.0-r1` and `L-YBXJ-ADJNSM` are the original repository's values. An
  operator that is a later release may no longer accept them. If it rejects
  the combination, set a version and license it lists as valid.
