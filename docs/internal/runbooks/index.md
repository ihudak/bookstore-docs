---
title: Runbooks
description: Step-by-step procedures for operating Bookstore—redeploying, resetting the databases, getting a shell in a pod, and removing the app from a cluster.
type: how-to
audience: engineering
visibility: internal
order: 30
changelog:
  - 2026-12-10 Noted that ratings stay when restarting ingest deletes the shop data.
---
<!-- docs-visibility: internal -->

Each runbook says when to use it, what to check first, the steps, and how to roll back. Run the commands from the code repository's `k8s/` folder, with `kubectl` pointed at the right cluster.

| Runbook | Use it when |
|---|---|
| [Redeploy](redeploy.md) | A new release, a changed manifest or a changed config map has to reach the cluster. |
| [Reset the databases](reset-databases.md) | The data is corrupt, the credentials changed, or a clean start is needed. |
| [Get a shell in a pod](shell-into-a-pod.md) | A service misbehaves and its logs are not enough. |
| [Remove the app](remove-the-app.md) | Bookstore has to leave a cluster. |

Restarting the `ingest` pod, which most of these do, deletes all shop data except ratings about 6 minutes later and restarts the load generator 6 minutes after that. Warn the people using the cluster first.
