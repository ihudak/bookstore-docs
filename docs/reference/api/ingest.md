---
title: Ingest API
description: Endpoints of the Bookstore ingest service—the load generator that fills the shop and keeps it shopping—plus the versions of all services.
type: reference
order: 90
changelog:
  - 2026-12-09 Stated that generated ratings need a paid order for the book, and that starting the generator or deleting all data leaves ratings in place.
---

The `ingest` service is the load generator. It calls the other services' APIs to create data and to shop. Every path below is on the service itself; through the ingress, prefix it with `/api/ingest`. For the screen that drives it, see [Run the load generator](../../guides/load-generator.md).

## Generator

| Method | Path | Purpose | Body / parameters |
|---|---|---|---|
| `POST` | `/api/v1/ingest` | Start the generator, or stop it if it is running. Starting deletes all data in every service first, except ratings. | A [generator request](#generator-request) |
| `GET` | `/api/v1/ingest/status` | The generator's status, as plain text. | — |
| `DELETE` | `/api/v1/ingest` | Delete all data in every service except ratings. If the generator is running, stop it instead and delete nothing. | — |
| `POST` | `/api/v1/ingest/books` | Create books only. | `numBooksVend`, `numBooksNotvend`, `numBooksRandVend`, `randomPrice` |
| `POST` | `/api/v1/ingest/clients` | Create clients only. | `numClients` |
| `POST` | `/api/v1/ingest/storage` | Put books into storage only. Books must exist. | `numStorage`, `numBooksPerStorage` |
| `POST` | `/api/v1/ingest/carts` | Create cart lines only. Books and clients must exist. | `numCarts` |
| `POST` | `/api/v1/ingest/orders` | Place orders only. Books, clients, and stock must exist. | `numOrders`, `numBooksPerOrder`, `randomPrice` |
| `POST` | `/api/v1/ingest/orders/submit` | Pay for orders this generator placed, picked at random. | `numSubmitOrders` |
| `POST` | `/api/v1/ingest/orders/cancel` | Same as `/orders/submit` in this version, despite its name. | `numSubmitOrders` |
| `POST` | `/api/v1/ingest/ratings` | Create ratings only. Books, clients, and paid orders must exist. Each rating pairs a client and a book at random, and `ratings` saves it only when that client has a paid order for that book. Refused ratings are not reported: `message` still reads `Ok`. | `numRatings` |

The `ratings` service doesn't remove every rating at once, so the generator's request to remove all ratings is refused and ignored; see [Ratings API](ratings.md).

Every `POST` takes the whole generator request and reads only the fields listed. Except for `/books` and `/clients`, a `POST` sent while the generator is running stops the generator and creates nothing; its `message` reads `Generation Stopped`.

`GET /api/v1/ingest/status` returns one of:

| Status | Meaning |
|---|---|
| `Data Generation is in progress` | The generator is running. |
| `Data Generation is being stopped...` | A stop was asked for; the current step is finishing. |
| `Data Generation is OFF` | The generator is not running. |
| `Data Generation is dead` | The generator stopped without being asked to. |

### Generator request

| Field | Type | Meaning |
|---|---|---|
| `numBooksVend` | integer | Vendible books to create. |
| `numBooksNotvend` | integer | Books to create that aren't vendible. |
| `numBooksRandVend` | integer | Books to create, each vendible or not at random. |
| `numClients` | integer | Clients to create. |
| `numStorage` | integer | Books to put into storage; at most the number of books. |
| `numBooksPerStorage` | integer | Copies per book in storage; `0` for a random number. |
| `numCarts` | integer | Cart lines to create. |
| `numOrders` | integer | Orders to place. |
| `numSubmitOrders` | integer | Orders to pay for. |
| `numBooksPerOrder` | integer | Copies per order; `0` for 1 to 3 at random. |
| `randomPrice` | boolean | `true` for random book prices; `false` prices every generated book at $12. |
| `numRatings` | integer | Ratings to create. |
| `continuousLoad` | boolean | `true` to repeat rounds until stopped; `false` for one round. |

The response is the request with `code` and `message` added, such as `Generation In Loop Started`, `One-time Generation Started`, `Stopping the Data Generator...` or `Ok`.

## Settings

The `ingest` service also stores settings records for the web app.

| Method | Path | Purpose | Body / parameters |
|---|---|---|---|
| `GET` | `/api/v1/settings` | List all settings. | — |
| `GET` | `/api/v1/settings/{id}` | Get one setting. | `id` in the path |
| `POST` | `/api/v1/settings` | Create a setting. | A [setting](../data-model.md#setting) |
| `PUT` | `/api/v1/settings/{id}` | Replace a setting. | `id` in the path; a setting |
| `DELETE` | `/api/v1/settings/{id}` | Delete a setting. | `id` in the path |

## Versions

| Method | Path | Purpose |
|---|---|---|
| `GET` | `/api/v1/version` | The [versions](../data-model.md#version) of all services, `ingest` first. A service that doesn't answer in time is listed with the error as its `status`. |
| `GET` | `/api/v1/version/ingest` | The version of `ingest` alone, with the generator's status. |

The web app's **Versions** screen shows `GET /api/v1/version`.
