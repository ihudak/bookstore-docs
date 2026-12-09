---
title: Get started
description: Install Bookstore on Kubernetes and open the web app.
type: tutorial
audience: user
visibility: public
order: 20
---

Bookstore runs on Kubernetes. Every service, the web app and both databases are published as container images, so an install is a matter of configuring a few files and applying them to a cluster.

1. Check the [requirements](requirements.md): a Kubernetes cluster with enough room, an ingress controller and `kubectl`.
2. Follow [Install Bookstore](install.md): configure the ingress host, the config maps and the secret, choose the instrumentation, deploy, and open the web app.

When the web app opens, carry on with the [guides](../guides/index.md), or start the load generator and watch the traffic in Dynatrace.
