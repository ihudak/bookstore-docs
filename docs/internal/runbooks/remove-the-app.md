---
title: Remove the app
description: Remove Bookstore from a Kubernetes cluster—only the services, or everything including data, configuration, the namespace and the ingress controller.
type: runbook
audience: engineering
visibility: internal
order: 40
---
<!-- docs-visibility: internal -->

## Trigger

- Bookstore is no longer needed on a cluster.
- A clean reinstall is wanted.

## Checks

1. Confirm the cluster: `kubectl config current-context`.
2. Confirm nobody needs the data. `delete.sh -all` deletes it, with no backup.
3. Check whether other applications use the `ingress-nginx` controller before you remove it.

## Steps

1. Remove the services and the web app, keeping data, configuration and the namespace:

    ```bash
    bash delete.sh
    ```

2. To remove everything else too—the ingress, the databases with their volumes, the secret, both config maps and the namespace:

    ```bash
    bash delete.sh -all
    kubectl get namespace bookstore     # wait until it is gone
    ```

3. If nothing else uses it, remove the ingress controller:

    ```bash
    helm uninstall ingress-nginx -n ingress-nginx
    kubectl delete namespace ingress-nginx
    ```

## Rollback

- **After step 1:** `bash restart.sh -nodb -web` brings the services back on the kept data.
- **After step 2:** reinstall from scratch; see [Install Bookstore](../../get-started/install.md). The data is gone.
