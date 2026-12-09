---
title: Get a shell in a pod
description: Open a shell in a Bookstore service or database pod, look at its environment and logs, call other services from inside, and attach a Java debugger.
type: runbook
audience: engineering
visibility: internal
order: 30
---
<!-- docs-visibility: internal -->

## Trigger

A service misbehaves, and its logs and its `GET /api/v1/version` answer are not enough.

## Checks

1. Find the pod and its state: `kubectl get pods -n bookstore`.
2. Read its recent log first: `kubectl logs -n bookstore deployment/<service> --tail=200`. For a pod that restarted, add `--previous`.

## Steps

1. Open a shell. The images have `sh`; the Ubuntu-based ones also have `bash`.

    ```bash
    kubectl exec -it -n bookstore deployment/<service> -- sh
    ```

2. Look at what the service was given:

    ```bash
    env | grep -E '^DT_|^AGENT|^OTEL_' | grep -v -E 'TOKEN|PASS'    # never print the secrets
    ```

3. Call the service and its neighbours from inside the cluster:

    ```bash
    curl -s localhost:8080/actuator/health
    curl -s http://$DT_BOOKS_SERVER/api/v1/version
    ```

    Where an image lacks `curl`, use `wget -qO- <url>`.

4. For a database, open a shell in `deployment/mysql` or `deployment/postgres` and use its client: `mysql -u "$MYSQL_ROOT_USER" -p dt_books_clients`, or `psql -U "$POSTGRES_USER" dt_books_books`. The pods take these variables from the secret.
5. To attach a debugger, forward the debug port and attach your IDE to `localhost:5005`:

    ```bash
    kubectl port-forward -n bookstore deployment/<service> 5005:5005
    ```

    Attaching can pause the service. Detach when done.

## Rollback

Nothing to roll back for reading. If you changed anything inside the pod, restart it to discard the change: `kubectl rollout restart deployment/<service> -n bookstore`.
