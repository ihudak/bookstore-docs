---
title: Roles
description: The people who work with Bookstore, and what each of them does with it.
type: explanation
order: 40
---

Bookstore has no sign-in and no permissions: anyone who can reach the web app or an API can do everything. The roles below describe the people who work with it, not accounts in the application.

| Role | What they do | Where to start |
|---|---|---|
| **Shop administrator** | Manages the shop through the web app: books, clients, carts, stock, orders and ratings. Starts and stops the load generator. | [Guides](../guides/index.md) |
| **Operator** | Deploys Bookstore on Kubernetes, configures the Dynatrace tenant and the agents, and keeps it running. | [Get started](../get-started/index.md), [Administration](../administration/index.md) |
| **Developer** | Builds and changes the services and the web app, and calls the REST APIs directly. | [Reference](../reference/index.md) |

A **client** in Bookstore is a customer record (a name and an email address), not a person who signs in. Carts, orders and ratings belong to a client by its email address.
