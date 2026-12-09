---
title: Reset the databases
description: Delete Bookstore's MySQL and PostgreSQL databases with their volumes and create them fresh—for corrupt data, changed credentials or a clean start.
type: runbook
audience: engineering
visibility: internal
order: 20
---
<!-- docs-visibility: internal -->

This deletes all data, irreversibly. To empty the shop without touching the databases, use **Clean Up** on the load generator's screen instead.

## Trigger

- Changed database credentials in `secret.yaml`: the servers keep the credentials they were created with.
- A database pod fails to start because of its stored data.
- A clean start is wanted, with fresh schemas.

## Checks

1. Confirm nobody needs the data. Nothing backs it up.
2. Check the credentials in `secret.yaml`. Keep `DT_MYSQL_USER` and `DT_PG_USER` as shipped: MySQL creates no user from `DT_MYSQL_USER`, so another name leaves the MySQL services unable to connect; the PostgreSQL init script makes the shipped user own the databases, so a fresh PostgreSQL with another user fails its init.

## Steps

1. Delete both servers and their persistent volume claims:

    ```bash
    kubectl delete -f databases.yaml
    kubectl get pvc -n bookstore          # wait until mysql-pvc and postgres-pvc are gone
    ```

2. Create them again; the init scripts create the service databases:

    ```bash
    kubectl apply -f secret.yaml
    kubectl apply -f databases.yaml
    kubectl wait --for=condition=available deployment/mysql deployment/postgres -n bookstore --timeout=5m
    ```

3. Restart the services, so they reconnect and recreate their schemas:

    ```bash
    kubectl rollout restart deployment -n bookstore
    ```

4. Check `GET /api/v1/version` on `ingest`: every other service's row reads `OK`, and `ingest`'s own row shows the load generator's status. The record counts read `0` until the load generator starts, about 12 minutes after `ingest` restarted.

## Rollback

None: the deleted volumes cannot be restored. If the new servers fail to start, read their logs (`kubectl logs -n bookstore deployment/mysql`, or `deployment/postgres`), correct `secret.yaml`, and repeat from step 1.
