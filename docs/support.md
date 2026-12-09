---
title: Support
description: How to report a Bookstore problem or ask a question—where to open an issue, what to include in it, and what to expect afterwards.
type: how-to
order: 90
---

Bookstore is maintained in its public GitHub repository. Report problems and ask questions there.

## Before you report

Check [Troubleshooting](troubleshooting/index.md), the [FAQ](troubleshooting/faq.md) and [Known issues](troubleshooting/known-issues.md).

## Open an issue

1. Go to [github.com/ihudak/bookstore/issues](https://github.com/ihudak/bookstore/issues).
2. Search the open issues for yours.
3. If it isn't there, select **New issue** and include:
    - the Bookstore version, from the **Versions** screen or `GET /api/v1/version`;
    - your cluster: Docker Desktop, AKS, Minikube or another;
    - the image variant (`agents`, `preinstrument` or `noagent`) and the agent of the service involved;
    - what you did, what you expected, and what happened instead;
    - the output of `kubectl get pods -n bookstore`, and the log of the service involved.

!!! warning "Remove secrets first"
    Never paste your Dynatrace token, your database passwords or your `secret.yaml` into an issue. Remove them from logs and configuration before you attach them.

## What to expect

Bookstore is a demo application, maintained on a best-effort basis. No response time is guaranteed, and fixes ship in a later release. See [What's new](whats-new/index.md).
