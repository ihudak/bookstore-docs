---
title: Run the load generator
description: Fill Bookstore with generated books, clients, stock, carts, orders and ratings, keep it shopping, and check service versions.
type: how-to
order: 70
changelog:
  - 2026-12-10 Included screenshots of the Data Generator and Versions screens.
  - 2026-12-09 Clarified that the generator no longer removes ratings and that most of its ratings are refused, because a rating needs a paid order for the book.
---

The load generator is the `ingest` service. It creates data and shops through the same APIs as the web app, so every service has traffic. Go to **Ingest** in the menu: the **Data Generator** screen shows the generator's status at the top.

!!! danger "Generating data deletes existing data"
    Starting the generator first deletes every order, cart, stock line, client, and book in Bookstore. Ratings are not deleted: the ratings service doesn't remove every rating at once. Do not start it on data you want to keep.

## Generate data

![The Data Generator screen before generation starts: the Generate Data button, the Endless Generation switch, and fields for books, clients, storage, carts, orders, and ratings](../assets/data-generator.png){ width="400" }

1. Set how much of each kind of data to create:

    | Section | Field | Meaning |
    |---|---|---|
    | Books | **Vendible Books** | Books that can be ordered. |
    | | **Non-Vendible Books** | Books that cannot be ordered. |
    | | **Randomly Vended (50%/50%) Books** | Books that are vendible or not, at random. |
    | Clients | **Clients** | Clients to create. |
    | Storage | **ISBNs in Storage** | Books to put into storage, at most the number of books. |
    | | **Books / ISBN** | Copies per book; `0` for a random number. |
    | Carts | **Carts** | Cart lines to create. |
    | Orders | **Not Submitted Orders** | Orders to place. |
    | | **Orders to Submit** | Orders to pay for. |
    | | **Books per ISBN** | Copies per order; `0` for a random number. |
    | | **Random Price** | Give generated books random prices. Clear it to price every book at $12. |
    | Ratings | **Ratings** | Ratings to try to create. Each pairs a client and a book at random and is saved only when that client has a paid order for that book, so most are refused. |

2. To keep generating until you stop it, select **Endless Generation**. Otherwise the generator makes one round and stops.
3. Select **Generate Data**. The status reads *Data Generation is in progress*.

In each round, the generator replaces the orders, carts, and stock. It also places and pays for orders and adds ratings. Ratings from earlier rounds stay, and a generated rating for a client and book that already have one changes that rating. Books and clients are kept between rounds when there are enough of them.

## When Bookstore starts the generator itself

You don't have to start the generator after a deployment. Each time the `ingest` pod starts, a helper container in it:

1. Waits about 6 minutes, then deletes the shop's orders, carts, stock, clients, and books. Its request to remove every rating is refused and it carries on, so ratings stay.
2. Waits about 6 more minutes, then starts **Endless Generation** with these settings:

    | Field | Value |
    |---|---|
    | Vendible Books | 2000 |
    | Non-Vendible Books | 100 |
    | Randomly Vended Books | 50 |
    | Clients | 1500 |
    | ISBNs in Storage | 2000 |
    | Books / ISBN | 0 (random) |
    | Carts | 1000 |
    | Not Submitted Orders | 500 |
    | Orders to Submit | 455 |
    | Books per ISBN | 0 (random) |
    | Random Price | selected |
    | Ratings | 700 |

Data entered by hand therefore lasts only until the `ingest` pod next starts, except ratings, which stay. To work with your own data, wait for the generator to start, then stop it and select **Clean Up**.

## Stop generating

Select **Stop Generating**. The status reads *Data Generation is being stopped...* until the current step finishes, then *Data Generation is OFF*. The data stays in place.

## Generate one kind of data

Each section has its own **Generate … Only** button, which creates only that kind of data and ignores the other fields. Create books and clients first: stock and carts need them, and orders also need stock. Ratings need paid orders, so create and pay for orders before generating ratings. Even then, only a rating whose randomly chosen client has a paid order for its randomly chosen book is saved.

## Clean up

Select **Clean Up** to delete all data from every service except ratings, which stay. The button is unavailable while the generator runs.

To remove ratings, delete them one at a time with `DELETE /api/v1/ratings/{id}`; see [Ratings API](../reference/api/ratings.md) and [Known issues](../troubleshooting/known-issues.md).

## Check service versions

Go to **Versions** in the menu. It lists every service with its version, build date, image version, status, message, the agent it runs with, and whether that agent is preloaded. Use it to confirm that a deployment runs what you expect.

![The Versions screen: each service with its version, build date, image version, status, message, agent, and agent preload](../assets/services-versions.png)
