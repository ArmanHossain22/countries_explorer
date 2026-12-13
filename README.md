# Countries Explorer

A Flutter app that lists every country from a public GraphQL API, with search and a details screen.

Built to practise production patterns: **Clean Architecture**, **BLoC/Cubit**, **GraphQL**, **unit, widget and integration tests**, and **CI/CD with GitHub Actions and Codemagic**.

![CI](https://github.com/ArmanHossain22/countries_explorer/actions/workflows/ci.yml/badge.svg)

## Features

- Country list loaded with a GraphQL query (cache-first, pull-to-refresh skips the cache)
- Local search by name or country code
- Details screen loaded with a GraphQL query that uses a variable (`$code: ID!`)
- Loading, error and retry states on both screens

## Tech stack

| Area | Choice |
|---|---|
| State management | `flutter_bloc` (Bloc for the list, Cubit for details) |
| API | `graphql` (pure Dart client) wrapped in `GraphQLService` |
| Dependency injection | `get_it` |
| Errors | Exceptions in the data layer, `Result<T>` (`Ok` / `Err`) with `Failure`s above it |
| Tests | `flutter_test`, `bloc_test`, `mocktail`, `integration_test` |
| CI/CD | GitHub Actions, Codemagic |

## Architecture

```
lib/
├── main.dart                 # entry point: set up DI, run the app
├── app/app.dart              # MaterialApp, theme, first screen
├── core/                     # shared by every feature
│   ├── constants/            # API URL, widget keys for tests
│   ├── di/                   # get_it registrations
│   ├── error/                # exceptions (thrown) and failures (returned)
│   ├── network/              # GraphQLService wrapper
│   └── utils/                # Result<T>
└── features/countries/
    ├── domain/               # pure Dart: entities, repository contract, use cases
    ├── data/                 # GraphQL queries, models, data source, repository impl
    └── presentation/         # Bloc, Cubit, pages, widgets
```

Dependencies point inwards: `presentation -> domain <- data`. The domain layer knows nothing about Flutter, GraphQL or JSON.

## Run it

```bash
flutter pub get
flutter run
```

## Tests

```bash
flutter test                                   # unit + widget tests
flutter test integration_test/app_test.dart    # integration tests (needs an emulator or phone)
flutter test integration_test/live_api_test.dart  # optional: hits the real API
```

Integration tests use `FakeCountriesRepository`, so they never depend on the network.

## CI/CD

- **GitHub Actions** (`.github/workflows/ci.yml`): format check, analyze, unit/widget tests with coverage, integration tests on an Android emulator, release APK as a downloadable artifact.
- **Codemagic** (`codemagic.yaml`): Android CI with emulator tests, iOS CI with simulator tests and an unsigned build, and a tag-triggered release workflow that signs the app and sends it to Firebase App Distribution.

## API

[Countries GraphQL API](https://countries.trevorblades.com/graphql) by Trevor Blades.
