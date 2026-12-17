---
title: Integrations
description: How Bookstore connects to Dynatrace through OneAgent or OpenTelemetry, which image variant to deploy, and how to add the AWS Lambda bank check.
type: how-to
audience: user
visibility: public
order: 50
changelog:
  - 2026-12-10 Noted that ratings stay when restarting the ingest pod deletes the shop data.
---

Bookstore works with two outside systems, both optional: Dynatrace, which observes it, and AWS Lambda, which DynaPay can ask before approving a payment.

## Choose how each service is observed

Two choices decide whether and how a service is observed: the image variant, set for all services by `preset_deployment.sh`, and the agent, set per service in `bookstore-agents-configmap`.

| Image variant | `preset_deployment.sh` | What it holds |
|---|---|---|
| `agents` | `-g yes` | No agent until the pod starts; then it downloads the chosen agent from your Dynatrace environment and the OpenTelemetry project. Always the latest agent, at the cost of a slower start. |
| `preinstrument` | `-g pre` | OneAgent and the OpenTelemetry Java agent, built into the image. Quick to start; the agent is as new as the image. |
| `noagent` | `-g no` | No agent. Use it when the Dynatrace Operator instruments the cluster, or to run without Dynatrace. |

With the `agents` or `preinstrument` variant, set each service's agent in `k8s/config_agents.yaml`:

```yaml
data:
  books_agent: oneAgent     # Dynatrace OneAgent
  carts_agent: otelAgent    # OpenTelemetry Java agent
  ratings_agent: none       # no agent
```

In the `agents` and `preinstrument` images, a service set to `oneAgent` or `otelAgent` starts its agent with `DT_ENV_URL` from the config map and `DT_TOKEN` from the secret, whether or not they hold real values; with `-g yes`, a `oneAgent` service that can't download OneAgent exits. Without a Dynatrace environment, set the agents to `none`. With both set:

- **OneAgent** connects to your environment with the token.
- **The OpenTelemetry Java agent** sends traces, metrics and logs over OTLP to `<DT_ENV_URL>/api/v2/otlp`, with the token as its API token.

With the OpenTelemetry Java agent, each service reports itself as `<APP_NAME>.<service>.<SVC_SUFFIX>`, for example `BookStore.Books.dev`, with the ownership and cost attributes from the config map. With OneAgent, each service carries the tag `BookStore MicroService=BookStore.<Service>`. See [Configuration](../reference/configuration.md#names-and-resource-attributes).

With the `agents` or `preinstrument` variant and a token, each service's container also sends a deployment event with the release version to your environment when it starts.

To apply a change, reapply the config map and restart the deployments:

```bash
kubectl apply -f config_agents.yaml
kubectl rollout restart deployment -n bookstore
```

Restarting the `ingest` pod deletes all shop data except ratings about 6 minutes later; see [Administration](../administration/index.md#data).

The web app always runs from its `noagent` image.

### Token scopes

The token in `DT_TOKEN` needs:

| Scope | For |
|---|---|
| PaaS integration - Installer download | Downloading and connecting OneAgent. |
| Ingest OpenTelemetry traces | Traces from the OpenTelemetry Java agent. |
| Ingest metrics | Metrics from the OpenTelemetry Java agent. |
| Ingest logs | Logs from the OpenTelemetry Java agent. |
| Ingest events | The deployment events. |

## Check bank information with AWS Lambda

By default, DynaPay decides itself whether each payment goes through. To have it ask an AWS Lambda function instead:

1. Deploy a function that takes a POST with a JSON body such as `{"used_bank": "Value Banks Inc."}` and answers `200 OK` to approve. The code repository's `lambda-bankinfo/` folder holds a sample in Python, with setup steps in its header, and the small Node.js function it calls.
2. Put the function behind an API Gateway HTTP API, and note its URL.
3. In `k8s/configmap.yaml`, set `DT_BANK_CHECK: "lambda"` and `AWS_LAMBDA_URL` to the function's URL.
4. Apply the config map and restart the deployments: `kubectl apply -f configmap.yaml`, then `kubectl rollout restart deployment -n bookstore`.

DynaPay picks the bank name at random from a fixed list of ten. The sample function approves a name on its list and answers `400` otherwise. When the function answers with an error such as `400`, or can't be reached, DynaPay falls back to deciding itself. See [DynaPay API](../reference/api/dynapay.md).

The sample can carry the Dynatrace OneAgent layer for AWS Lambda, so that the bank check appears in the same traces as the payment.
