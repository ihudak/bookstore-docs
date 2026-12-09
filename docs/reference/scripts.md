---
title: Scripts
description: The Bookstore deployment scripts in the code repository's k8s folder—what each does, its flags, and its Windows equivalent.
type: reference
order: 30
---

The scripts live in the code repository's `k8s/` folder. Run them from that folder: they apply the manifests beside them by file name. The repository doesn't mark them executable, so run them with `bash`, as below.

## Deployment scripts

| Script | Windows | What it does |
|---|---|---|
| `preset_deployment.sh` | — | Writes the image variant, the service type and the namespace into the manifests. Run it once before the first deployment, and again to change those choices. |
| `restart.sh` | — | Deploys or redeploys Bookstore. |
| `delete.sh` | `delete.bat` | Removes the services, and optionally everything else. |
| `setup_ingress.sh` | — | Installs or upgrades the `ingress-nginx` controller with Helm. |
| — | `restart.bat` | Not a Windows form of `restart.sh`: it signs in to an AKS cluster whose names are placeholders, installs the Dynatrace Operator into the cluster, applies a `dynakube.yaml` that isn't in the folder, and never deploys the web app. Don't run it as it is. |
| — | `redeploy.cmd` | Restarts the nine service deployments in the `bookstore` namespace, so they pick up a changed config map or a new image. It doesn't restart the web app or the databases. |
| — | `rancher-ingress.cmd` | Forwards local port 8080 to port 80 of the ingress controller. Written for Rancher Desktop. |

### `preset_deployment.sh`

```bash
bash preset_deployment.sh -g yes -p min -f ubuntu -n bookstore
bash preset_deployment.sh -r
```

| Flag | Values | Effect |
|---|---|---|
| `-g` | `yes` (default), `no`, `pre` | Image variant. `yes`: the `agents` images, which download the agents when the pod starts. `pre`: the `preinstrument` images, with the agents built in. `no`: the `noagent` images. |
| `-p` | `min` (default), `all` | `min`: services are reachable only inside the cluster and through the ingress. `all`: every service gets an external `LoadBalancer` address, and so do each service's Java debug port and both databases, whose credentials are public in the code repository. Use `all` only on a private cluster. |
| `-f` | `ubuntu` (default), `alpine` | Base image of the services: the `latest` or the `alpine` tag. |
| `-n` | A namespace | Namespace to deploy into. Default `bookstore`. |
| `-r` | — | Reset the manifests to their placeholders. |
| `-h` | — | Show the usage. |

With no flags, the script applies its defaults: `-g yes -p min -f ubuntu -n bookstore`. The web app always gets the `web-noagent:latest` image, whatever the flags.

### `restart.sh`

```bash
bash restart.sh [-nodb] [-web]
```

In this order, the script:

1. Installs `ingress-nginx` with Helm, with the AKS health-probe annotation. Where the release already exists or the install does not apply, Helm reports an error and the script carries on.
2. Applies the namespace, both config maps and the secret.
3. Unless the first argument is `-nodb`, applies the databases and waits up to 15 seconds for them; press Enter to go on sooner.
4. Applies the nine services.
5. With `-web` as the first or second argument, applies the web app.
6. Applies the ingress.

Use `-nodb` to redeploy the services without touching the databases. The databases keep their data on persistent volume claims, so reapplying them doesn't lose it.

### `delete.sh`

```bash
bash delete.sh [-all]
```

Deletes the nine services and the web app. With `-all`, it also deletes the ingress, the databases and their persistent volume claims—and with them all data—the secret, both config maps and the namespace.

### `setup_ingress.sh`

```bash
bash setup_ingress.sh
```

Installs `ingress-nginx` into the `ingress-nginx` namespace from the `ingress-nginx` project's Helm repository, or upgrades it if it is already there. It is the generic form of the install in step 1 of `restart.sh`.

## Build scripts

These scripts build container images and push them to the project's own registry, so they need push rights to it. To deploy, use the published images instead.

| Script | What it does |
|---|---|
| `k8s/build_docker_all.sh` | Builds and pushes everything: the base images, the web app, and every service in its `noagent`, `agents` and `preinstrument` variants for x64 and arm64. |
| `k8s/push_docker.sh` | Builds and pushes one service image for one variant and architecture: `-p <service>`, `-g no\|yes\|pre`, `-a x64\|arm`. |
| `agents/push_docker.sh`, `noagent/push_docker.sh`, `web/push_docker.sh`, `web/base/noagent/push_docker.sh` | Build and push the base images the service and web app images start from. |
| `k8s/dos2unix_all.sh` | Converts every file in the repository to Unix line endings. Run it after checking out on Windows if the scripts fail with `\r` errors. |
