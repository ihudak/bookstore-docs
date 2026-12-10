---
title: Frequently asked questions
description: Short answers to common Bookstore questions—sign-in, real payments, where data lives, running without Dynatrace, and why data disappears.
type: how-to
order: 20
changelog:
  - 2026-12-10 Noted that ratings stay when the shop data is deleted.
---

**Do I need an account to use Bookstore?**
No. Bookstore has no sign-in: anyone who reaches the web app or the APIs can use them.

**Does Bookstore take real payments?**
No. DynaPay is a simulated payment gateway. No money moves.

**Can I run Bookstore without Dynatrace?**
Yes. Deploy the `noagent` images, or set every service's agent to `none`. See [Integrations](../integrations/index.md).

**Can I mix OneAgent and OpenTelemetry?**
Yes. Each service has its own agent setting, and the shipped configuration already mixes both.

**Why did the data I entered disappear?**
The `ingest` pod deletes all shop data except ratings about 6 minutes after it starts, and starting the load generator deletes the same data. See [Administration](../administration/index.md#data).

**Why are there thousands of books I didn't add?**
The load generator starts by itself about 12 minutes after the `ingest` pod starts, and keeps generating until you stop it. Select **Stop Generating** on the **Ingest** screen.

**Why was my order refused when I paid?**
The book's price may have risen, storage may hold too few copies, or DynaPay may have declined the payment. See [Place and pay for orders](../guides/orders.md#pay-for-an-order).

**Where is the data stored?**
In two databases in the cluster: MySQL for clients, carts and ratings; PostgreSQL for books, stock, orders and the load generator's settings. See [Data model](../reference/data-model.md).

**Can I call the APIs directly?**
Yes. See [API reference](../reference/api/index.md).
