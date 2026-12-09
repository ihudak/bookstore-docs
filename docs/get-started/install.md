---
title: Install Bookstore
description: Configure and deploy Bookstore on a Kubernetes cluster, then check that the web app answers.
type: how-to
order: 30
---

All files named below are in the `k8s/` folder of the [code repository](https://github.com/ihudak/bookstore). Run every command from that folder.

## 1. Install an ingress controller

The web app and the services are reached through one NGINX ingress. Install the controller once per cluster.

=== "Docker Desktop (Helm)"

    ```bash
    helm upgrade --install ingress-nginx ingress-nginx \
      --repo https://kubernetes.github.io/ingress-nginx \
      --namespace ingress-nginx --create-namespace
    ```

    Restart Docker Desktop afterwards.

=== "Docker Desktop (kubectl)"

    ```bash
    kubectl apply -f https://raw.githubusercontent.com/kubernetes/ingress-nginx/controller-v1.8.2/deploy/static/provider/cloud/deploy.yaml
    ```

    Restart Docker Desktop afterwards.

=== "AKS"

    ```bash
    helm repo add ingress-nginx https://kubernetes.github.io/ingress-nginx
    helm repo update
    helm install ingress-nginx ingress-nginx/ingress-nginx \
      --create-namespace --namespace ingress-nginx \
      --set controller.service.annotations."service\.beta\.kubernetes\.io/azure-load-balancer-health-probe-request-path"=/healthz
    ```

=== "Minikube"

    ```bash
    minikube addons enable ingress
    ```

## 2. Set the host name

In `ingress.yaml`, set `host` to the name you will open Bookstore at. On Docker Desktop the file already uses `kubernetes.docker.internal`:

```yaml
rules:
  - host: kubernetes.docker.internal
```

## 3. Configure the config maps and the secret

1. In `configmap.yaml`, set:
    - `DT_ENV_ID` and `DT_ENV_URL`: your Dynatrace environment ID and URL, for example `https://<environment-id>.live.dynatrace.com` for SaaS.
    - `BOOKSTORE_BASE_SRV_URL`: `http://<host>/api`, with the host from step 2.
    - Optionally `DT_BANK_CHECK` and `AWS_LAMBDA_URL`, to check bank information with AWS Lambda. See [Integrations](../integrations/index.md).
2. In `config_agents.yaml`, choose the agent for each service: set every `<service>_agent` key to `oneAgent`, `otelAgent` or `none`.
3. In `secret.yaml`, set `DT_TOKEN` to your Dynatrace token, base64-encoded on one line:

    ```bash
    echo -n <token> | base64 -w 0    # on macOS, leave out -w 0
    ```

    The same secret holds the MySQL and PostgreSQL user names and passwords (`DT_MYSQL_USER`, `DT_MYSQL_PASS`, `DT_PG_USER`, `DT_PG_PASS`). The databases and the services both read them from here. Keep both user names as shipped: any other name leaves the services unable to connect (see [Known issues](../troubleshooting/known-issues.md)). Change the passwords, if at all, before the databases are first deployed.

Every key is described in the [configuration reference](../reference/configuration.md).

## 4. Choose the images

`preset_deployment.sh` writes the image variant, the namespace and the service type into the deployment files. Run it once before deploying:

```bash
bash preset_deployment.sh -g yes -n bookstore
```

| Flag | Values | Effect |
|---|---|---|
| `-g` | `yes` (default), `no`, `pre` | `yes`: images that load OneAgent or OpenTelemetry at start, as `config_agents.yaml` says. `no`: images without agents. `pre`: images with the agent built in. |
| `-p` | `min` (default), `all` | `min`: services are reachable only inside the cluster and through the ingress. `all`: every service gets an external `LoadBalancer` address, and so do each service's Java debug port and both databases, whose credentials are public in the code repository. Use `all` only on a private cluster. |
| `-f` | `ubuntu` (default), `alpine` | The base image flavour of the services. |
| `-n` | a name, default `bookstore` | The namespace to deploy into. |
| `-r` | | Reset the files to their templates. |

!!! warning "No Dynatrace environment?"
    With `-g yes`, a service whose agent is `oneAgent` downloads OneAgent from `DT_ENV_URL` when it starts. Without a reachable Dynatrace environment and a valid token, the download fails, the container exits, and the pod goes into `CrashLoopBackOff`; the shipped `config_agents.yaml` sets `oneAgent` for `books`, `orders`, `dynapay` and `ingest`. To run Bookstore without Dynatrace, use `-g no`, or set every agent in `config_agents.yaml` to `none`.

## 5. Deploy

Apply the files in this order:

```bash
kubectl apply -f namespace.yaml
kubectl apply -f configmap.yaml
kubectl apply -f config_agents.yaml
kubectl apply -f secret.yaml
kubectl apply -f databases.yaml      # wait until both databases are running
kubectl apply -f clients.yaml -f books.yaml -f carts.yaml -f storage.yaml \
  -f orders.yaml -f ratings.yaml -f payments.yaml -f dynapay.yaml -f ingest.yaml
kubectl apply -f web.yaml
kubectl apply -f ingress.yaml
```

Or let the script do it: `bash restart.sh -web` applies everything above, waits 15 seconds for the databases and deploys the web app. The script also runs the AKS form of the Helm install of `ingress-nginx` first; where that install does not apply, it reports an error and the script carries on. On Windows, run the `kubectl` commands above: `restart.bat` is not the same script (see [Scripts](../reference/scripts.md#deployment-scripts)).

## 6. Check the installation

1. Wait until every pod is running:

    ```bash
    kubectl get pods -n bookstore
    ```

2. Ask a service for its version through the ingress, for example `books`:

    ```bash
    curl http://kubernetes.docker.internal/api/books/api/v1/version
    ```

3. Open `http://kubernetes.docker.internal/` in a browser. The web app opens on the **Clients** screen.

Next, add some data in the [guides](../guides/index.md), or start the load generator.
