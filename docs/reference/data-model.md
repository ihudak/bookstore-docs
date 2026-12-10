---
title: Data model
description: The records Bookstore stores—books, clients, carts, stock, orders and ratings—plus payments, versions and settings, with every field and its rules.
type: reference
order: 40
changelog:
  - 2026-12-09 Revised the rating's rules (whole stars from 1 to 5, one rating per client and book, comments never returned) and described the new rating summary.
---

Each service owns its records and its own database. Records refer to each other by value, not by key: a cart, an order, or a rating names its client by email address and its book by ISBN. No service checks those references after a record is created, so deleting a book or a client leaves the records that name it in place.

| Record | Service | Database |
|---|---|---|
| [Book](#book) | `books` | PostgreSQL |
| [Client](#client) | `clients` | MySQL |
| [Cart](#cart) | `carts` | MySQL |
| [Storage](#storage) | `storage` | PostgreSQL |
| [Order](#order) | `orders` | PostgreSQL |
| [Rating](#rating) | `ratings` | MySQL |
| [Rating summary](#rating-summary) | `ratings` | Not stored |
| [Payment](#payment) | `payments`, `dynapay` | Not stored |
| [Version](#version) | every service | Not stored |
| [Setting](#setting) | `ingest` | PostgreSQL |

Every record with an `id` gets it from the database when it is created. Omit `id` when you create a record, and send it when you replace one.

## Book

| Field | Type | Rules |
|---|---|---|
| `id` | integer | Set by the database. |
| `isbn` | string | 13 digits, no dashes or spaces. Unique. |
| `title` | string | |
| `author` | string | |
| `language` | string | Two-letter code, such as `en`. |
| `price` | number | More than 0 and less than 1,000,000; rounded to 2 decimals. |
| `published` | boolean | `true` when the book is vendible: it can be ordered. |

## Client

| Field | Type | Rules |
|---|---|---|
| `id` | integer | Set by the database. |
| `firstName` | string | |
| `lastName` | string | |
| `email` | string | A valid email address. Unique. |

## Cart

One line per client and book.

| Field | Type | Rules |
|---|---|---|
| `id` | integer | Set by the database. |
| `email` | string | The client's email address. |
| `isbn` | string | The book's ISBN. |
| `quantity` | integer | 0 or more. |
| `createdAt`, `updatedAt` | date and time | Set by the service. |

## Storage

One stock line per book.

| Field | Type | Rules |
|---|---|---|
| `id` | integer | Set by the database. |
| `isbn` | string | The book's ISBN. Unique. |
| `quantity` | integer | Copies on hand; 0 or more. |
| `createdAt`, `updatedAt` | date and time | Set by the service. |

## Order

One order per client and book.

| Field | Type | Rules |
|---|---|---|
| `id` | integer | Set by the database. |
| `email` | string | The client's email address. |
| `isbn` | string | The book's ISBN. |
| `quantity` | integer | 1 or more. |
| `price` | number | Price of one copy, taken from the catalogue when the order is placed. More than 0 and less than 1,000,000. |
| `completed` | boolean | `true` when the order is paid. The web app shows it as **Paid**. |
| `createdAt`, `updatedAt` | date and time | Set by the service. |

## Rating

One rating per client and book: the pair of `email` and `isbn` is unique.

| Field | Type | Rules |
|---|---|---|
| `id` | integer | Set by the database. |
| `email` | string | The client's email address. It must hold a paid order for the book when the rating is given or changed. Cannot be changed afterwards. |
| `isbn` | string | The book's ISBN: 13 digits, sent as a string or a number. Cannot be changed afterwards. |
| `rating` | integer | A JSON integer from 1 to 5. |
| `comment` | string | Optional. Stored, but returned by no response. On a change, an empty, absent, or spaces-only comment keeps the stored one. |
| `createdAt`, `updatedAt` | date and time | Set by the service: `createdAt` when the rating is first given, `updatedAt` on every change. |

!!! danger "Upgrading from an earlier release"
    When it starts, the `ratings` service adds the unique constraint `uk_ratings_email_isbn` to the `ratings` table as part of its schema update. It does not check for, report, or remove ratings that already share a client and book, and earlier releases allowed several ratings per client and book. Empty the `ratings` table before the new service starts, then confirm that the constraint exists.

## Rating summary

Returned by `GET /api/v1/ratings/summary` and `GET /api/v1/ratings/summaries`, and computed on each request. See [Ratings API](api/ratings.md).

| Field | Type | Meaning |
|---|---|---|
| `isbn` | string | The book's ISBN. |
| `count` | integer | The number of the book's ratings. |
| `average` | number | The average of the book's ratings, rounded half up to one decimal place. `null` when `count` is `0`. |

## Payment

`payments` and `dynapay` pass the same record. Neither stores it.

| Field | Type | Rules |
|---|---|---|
| `orderId` | integer | The order being paid. |
| `amount` | number | Price times quantity. |
| `email` | string | The client's email address. |
| `succeeded` | boolean | Set in the response: `true` if the payment went through. |
| `message` | string | Set in the response: `Payment succeeded` or `Payment failed`. |

## Version

Returned by `GET /api/v1/version` on every service.

| Field | Type | Meaning |
|---|---|---|
| `serviceId` | string | The service's name, such as `books`. |
| `ver` | string | The service's version. |
| `verDocker` | string | The version of the image it runs from. |
| `date` | string | The release date. |
| `status` | string | `OK` when the service answered. On `ingest`, the generator's status. |
| `message` | string | For a service with a database, the number of its records, such as `Count: 120`. |
| `agent` | string | The agent the service started with, or `NONE`. |
| `agentPreload` | string | Whether the agent was built into the image, or `NONE`. |

## Setting

Stored by `ingest` for the web app.

| Field | Type | Meaning |
|---|---|---|
| `id` | string | Tenant ID. |
| `env` | string | Environment type: `dev` or `sprint` in the web app. |
| `customUrl` | string | A custom URL. |
| `active` | boolean | Whether the setting is active. |
