---
title: Redeploy
description: Roll a new Bookstore release, a changed manifest or a changed config map out to a cluster, check it, and roll it back if it fails.
type: runbook
audience: engineering
visibility: internal
order: 10
changelog:
  - 2026-12-10 Noted that ratings stay when restarting ingest deletes the shop data.
---
<!-- docs-visibility: internal -->

## Trigger

- A new release is published and the cluster should run it.
- A manifest, `configmap.yaml`, `config_agents.yaml` or `secret.yaml` changed.

## Checks

1. Note what runs now: `kubectl get deployments -n bookstore -o wide`, and the versions from `curl http://kubernetes.docker.internal/api/ingest/api/v1/version`.
2. Check the pods are healthy before you start: `kubectl get pods -n bookstore`.
3. Warn the cluster's users: restarting `ingest` deletes all shop data except ratings about 6 minutes later.

## Steps

1. Update the code repository: `git pull`. If the manifests still hold placeholders such as `{AGENT}`, run `bash preset_deployment.sh` with the deployment's flags.
2. Apply the changes, leaving the databases alone:

    ```bash
    bash restart.sh -nodb -web
    ```

3. If only a config map or the secret changed, or a new release was published under `latest`, restart the deployments so they read the change and pull the image again:

    ```bash
    kubectl rollout restart deployment -n bookstore
    ```

    The manifests set no pull policy, so Kubernetes pulls again only for `latest`; with the `alpine` tag, it keeps the image it has. To move an `alpine` deployment to a new release, put the release's tag, such as `v1.9.1-alpine`, in the manifests' `image:` lines and apply them.

4. Wait for the rollout: `kubectl wait --for=condition=available deployment --all -n bookstore --timeout=10m`.
5. Check `GET /api/v1/version` on `ingest`: every other service's row reads `OK` with the expected version, and `ingest`'s own row shows the load generator's status.

## Rollback

- **Manifest or config map change:** revert the file (`git checkout <previous> -- <file>`), apply it, and restart the deployments.
- **New images under a moving tag:** pin the previous release's tag, such as `v1.8.9`, in the affected manifests' `image:` lines, apply them, and restart.
- **A single deployment:** `kubectl rollout undo deployment/<service> -n bookstore`.
