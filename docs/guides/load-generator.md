---
title: Run the load generator
description: Fill Bookstore with generated books, clients, stock, carts, orders and ratings, keep it shopping, and check service versions.
type: how-to
order: 70
---

The load generator is the `ingest` service. It creates data and shops through the same APIs as the web app, so every service has traffic. Open **Ingest** in the menu: the **Data Generator** screen shows the generator's status at the top.

!!! danger "Generating data deletes existing data"
    Starting the generator first deletes every rating, order, cart, stock line, client and book in Bookstore. Do not start it on data you want to keep.

## Generate data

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
    | Ratings | **Ratings** | Ratings to create. |

2. To keep generating until you stop it, select **Endless Generation**. Otherwise the generator makes one round and stops.
3. Select **Generate Data**. The status reads *Data Generation is in progress*.

In each round, the generator replaces the orders, carts and stock, places and pays for orders, and replaces the ratings. Books and clients are kept between rounds when there are enough of them.

## Stop generating

Select **Stop Generating**. The status reads *Data Generation is being stopped...* until the current step finishes, then *Data Generation is OFF*. The data stays in place.

## Generate one kind of data

Each section has its own **Generate … Only** button, which creates only that kind of data and ignores the other fields. Create books and clients first: stock and carts need them, and orders also need stock.

## Clean up

Select **Clean Up** to delete all data from every service. The button is unavailable while the generator runs.

## Check service versions

Open **Versions** in the menu. It lists every service with its version, build date, image version, status, message, the agent it runs with, and whether that agent is preloaded. Use it to confirm that a deployment runs what you expect.
