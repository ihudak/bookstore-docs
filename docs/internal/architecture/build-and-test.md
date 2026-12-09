---
title: Build and test
description: Build and test the Bookstore services with Gradle and the web app with Angular, and run everything on one machine without Kubernetes.
type: architecture
audience: engineering
visibility: internal
order: 30
---
<!-- docs-visibility: internal -->

## Services

The services build with the Gradle wrapper on Java 21, from the repository root. Spring Boot 3.5.3 and the dependency versions are set once, in the root `build.gradle`; the module `build.gradle` files are empty.

```bash
./gradlew build                     # build and test every module
./gradlew :books:build              # one module
./gradlew :books:test               # one module's tests
./gradlew build -x test             # build without tests, as the image workflow does
```

Every service gets the same dependencies: Spring Web, Actuator, `springdoc-openapi` (Swagger UI), Spring Data JPA, and the MySQL or the PostgreSQL driver. Spring Boot DevTools is included for local runs only.

### Tests

Each service has one test, `<Service>ApplicationTests.contextLoads`, which starts the Spring context under the `test` profile against an in-memory H2 database (`ddl-auto=create-drop`). It proves the context wires up; it tests no behaviour. The web app has unit tests next to its components (`*.spec.ts`), run with Karma.

## Web app

From `web/`:

```bash
npm install
ng serve                  # development server on http://localhost:4200
ng serve -c staging       # staging configuration
ng build                  # production build into dist/
ng test                   # unit tests, Karma
```

The Angular configurations choose the API addresses: `development` calls `http://localhost:8081` to `:8089`, `production` calls `http://kubernetes.docker.internal/api/<service>`, and `staging` targets Docker Desktop Kubernetes without the ingress.

## Run everything on one machine

1. Start the databases with the Compose files in `database/mysql/` and `database/pg/` (`docker compose up -d` in each). They listen on 3306 and 5432, keep their data in `./data`, and run the init scripts that create the service databases.
2. Start each service: `./gradlew :<service>:bootRun`. With `DT_BOOKSTORE_PROFILE` unset, the `dev` profile applies: each service listens on its own port, 8081 to 8089, and finds the databases and the other services on `localhost`.
3. Start the web app with `ng serve` and open `http://localhost:4200`.

Set `DT_MYSQL_USER`, `DT_MYSQL_PASS`, `DT_PG_USER` and `DT_PG_PASS` in the services' environment to match the Compose files.

## Swagger UI

Every service serves Swagger UI at `/swagger-ui/index.html` and its OpenAPI document at `/v3/api-docs`, for example `http://localhost:8082/swagger-ui/index.html` for `books`.
