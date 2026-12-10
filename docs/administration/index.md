---
title: Administration
description: Run Bookstore day to day—its namespace, what keeps or deletes its data, configuration changes, the ingress, and removing it from a cluster.
type: how-to
audience: user
visibility: public
order: 60
changelog:
  - 2026-12-10 Noted that ratings stay when the shop data is deleted, and linked to how to remove them.
---

Bookstore has no users, roles or sign-in to manage: anyone who reaches the web app or the APIs can change any data. Run it where only the people who should use it can reach it.

Run the commands on this page from the code repository's `k8s/` folder.

## Namespace

Everything runs in the `bookstore` namespace, except the ingress controller, which runs in `ingress-nginx`. To use another namespace, run `bash preset_deployment.sh -n <namespace>` before deploying; see [Scripts](../reference/scripts.md#preset_deploymentsh).

```bash
kubectl get pods -n bookstore
```

## Data

The databases keep their data on persistent volume claims of 2 GiB each, so it survives restarts of the database pods and every run of `restart.sh`.

Data is deleted when:

- the `ingest` pod starts: about 6 minutes later, it deletes all shop data except ratings, and about 6 minutes after that it starts the load generator, which keeps creating new data until stopped. See [Run the load generator](../guides/load-generator.md#when-bookstore-starts-the-generator-itself).
- someone starts the load generator, or selects **Clean Up** on its screen;
- someone selects **Delete All** on a screen, or calls a `delete-all` endpoint;
- `bash delete.sh -all` deletes the databases and their volume claims.

None of these but `bash delete.sh -all` removes ratings: the **Ratings** screen has no **Delete All**, and the ratings service refuses `delete-all`. To remove ratings, see [Manage ratings](../guides/ratings.md#remove-a-rating).

To redeploy the services without touching the databases, run `bash restart.sh -nodb -web`.

## Change the configuration

1. Edit `configmap.yaml`, `config_agents.yaml` or `secret.yaml`; see [Configuration](../reference/configuration.md).
2. Apply the file: `kubectl apply -f <file>`.
3. Restart the deployments, so they read the new values: `kubectl rollout restart deployment -n bookstore`. Re-running `restart.sh` is not enough: it reapplies the manifests, and unchanged deployments keep their pods.

Restarting the `ingest` pod deletes all shop data except ratings about 6 minutes later, as described in [Data](#data).

A changed database user name or password takes effect only on a database created after the change. For an existing database, delete it with its data first: `kubectl delete -f databases.yaml`, then `kubectl apply -f databases.yaml`.

## Ingress

Bookstore is reached through one NGINX ingress, defined in `ingress.yaml`, for the host `kubernetes.docker.internal`. To serve it under another name, change `host` in `ingress.yaml` and reapply it, and point that name at the ingress controller's address:

```bash
kubectl get svc -n ingress-nginx ingress-nginx-controller
```

With the web app on another host, also set `DT_ACTIVE_WEB_ENV` to `custom` and `BOOKSTORE_BASE_SRV_URL` to `http://<host>/api` in the config map, so the web app calls the APIs there.

## Remove Bookstore

To remove the services and the web app, keeping the data, the configuration and the namespace:

```bash
bash delete.sh
```

To remove everything, data included:

```bash
bash delete.sh -all
```

The ingress controller stays. To remove it too: `helm uninstall ingress-nginx -n ingress-nginx`.
