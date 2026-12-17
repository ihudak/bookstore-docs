---
title: Troubleshooting
description: Fix the problems people meet when running Bookstore—an unreachable web app, pods that do not start, empty screens, and refused orders.
type: how-to
audience: user
visibility: public
order: 70
changelog:
  - 2026-12-10 Noted that ratings stay when the shop data is deleted.
  - 2026-12-10 Reworded the step that checks service versions to match the guides.
---

Start with the pods: most problems show there first.

```bash
kubectl get pods -n bookstore
```

## The web app or the APIs can't be reached

**Symptom:** `http://kubernetes.docker.internal/` doesn't load, or `curl http://kubernetes.docker.internal/api/books/api/v1/version` fails.

1. Check that the ingress controller runs: `kubectl get pods -n ingress-nginx`. If there is none, install it; see [Install Bookstore](../get-started/install.md).
2. Check that the ingress exists and has an address: `kubectl get ingress -n bookstore`. If it is missing, run `kubectl apply -f ingress.yaml`.
3. On Docker Desktop, restart Docker Desktop after installing the ingress controller. The ingress often gets no address until then.
4. Check that the name resolves to the ingress. Docker Desktop maps `kubernetes.docker.internal` to your machine; on other clusters, add the name to your hosts file or your DNS, pointing at the controller's external address.
5. If the web app loads but its screens stay empty, see [The screens are empty](#the-screens-are-empty).

## A pod doesn't start

Find the pod and its reason:

```bash
kubectl get pods -n bookstore
kubectl describe pod -n bookstore <pod>
kubectl logs -n bookstore <pod>
```

| Status or log | Cause | Fix |
|---|---|---|
| `ImagePullBackOff`, `ErrImagePull` | The image name still holds a placeholder such as `{AGENT}`, or the cluster can't reach `ghcr.io`. | Run `bash preset_deployment.sh` and redeploy; check the cluster's internet access. |
| `CreateContainerConfigError` | The config map or the secret is missing. | Apply `configmap.yaml`, `config_agents.yaml` and `secret.yaml`. |
| `Pending` | The cluster has too little CPU or memory. | Give the cluster more resources; see [Requirements](../get-started/requirements.md). |
| `CrashLoopBackOff`, database errors in the log | The database isn't ready, or its credentials differ from the secret. | Wait a minute; if it persists, see [Change the configuration](../administration/index.md#change-the-configuration). |
| `CrashLoopBackOff`, agent errors in the log | `DT_ENV_URL` or `DT_TOKEN` is wrong. | Correct them, or set the service's agent to `none`; see [Integrations](../integrations/index.md). |

## The screens are empty

- Right after a deployment, Bookstore is empty until you create data or the load generator starts, about 12 minutes after the `ingest` pod. See [Run the load generator](../guides/load-generator.md).
- If a screen stays empty after that, go to **Versions**. A service listed with an error instead of `OK` is not answering: check its pod.

## Data I entered is gone

The `ingest` pod deletes all shop data except ratings about 6 minutes after it starts, and the load generator deletes the same data each time someone starts it. See [Administration](../administration/index.md#data).

## An order or a payment is refused

See the reasons in [Place and pay for orders](../guides/orders.md#pay-for-an-order) and the status codes in [Error codes](../reference/errors.md).

## Look inside a pod

```bash
kubectl exec -it -n bookstore deployment/<service> -- sh
```

Each service listens on port 8080 inside its pod. To reach one service from your machine, bypassing the ingress:

```bash
kubectl port-forward -n bookstore svc/books-svc 8082:82
curl http://localhost:8082/api/v1/version
```

See also the [FAQ](faq.md) and [Known issues](known-issues.md).
