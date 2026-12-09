---
title: Glossary
description: The terms this portal uses, each defined once.
type: reference
order: 50
---

| Term | Meaning |
|---|---|
| **Agent** | The observability agent a service starts with: Dynatrace OneAgent (`oneAgent`), the OpenTelemetry Java agent (`otelAgent`) or none (`none`). Chosen per service in the agents config map. |
| **Bank-information check** | The check DynaPay makes before it accepts a payment: either an AWS Lambda function or a built-in random check, depending on configuration. |
| **Book** | A catalogue entry, identified by its ISBN, with a title, an author, a language, a price and a vendible flag. |
| **Cart** | The copies of one book a client wants, with a quantity. A client has one cart line per book. |
| **Client** | A customer record: first name, last name and an email address, which is unique. Not a sign-in account. |
| **DynaPay** | The payment provider simulated inside Bookstore. The `payments` service forwards every payment to it. |
| **Ingest a book** | Add copies of a book to storage, for example when a delivery arrives. |
| **Ingress** | The Kubernetes entry point that serves the web app at `/` and each service under `/api/<service>/` from one host name. |
| **ISBN** | The 13-digit International Standard Book Number that identifies a book, written as digits only. |
| **Load generator** | The `ingest` service, which creates data and shops continuously to keep the other services busy. |
| **Order** | A client's request to buy copies of one book. An order is either not paid or paid (*completed*). A client has one order per book. |
| **Rating** | A score from 1 to 5, with an optional comment, given by a client to a book. |
| **Sell a book** | Take copies of a book out of storage, as an order does when it is paid. |
| **Storage** | The stock: how many copies of each ISBN are available. |
| **Submit an order** | Pay for an order: its copies leave storage and the payment goes through `payments` and DynaPay. |
| **Vend a book** | Toggle whether a book is vendible. |
| **Vendible** | A book that can be ordered. Orders for a book that is not vendible are refused. |
| **Version** | The build information every service reports: its version, image, build date, status and agent. |
