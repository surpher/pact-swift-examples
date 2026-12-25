# pact-swift-examples

[![Examples](https://github.com/surpher/pact-swift-examples/actions/workflows/test_projects.yml/badge.svg)](https://github.com/surpher/pact-swift-examples/actions/workflows/test_projects.yml)

Two small projects that use [pact-swift][pact-swift] to test the contract between an app and the service it talks to.

| Folder | What it is | What its tests do |
| --- | --- | --- |
| [`Consumer`](Consumer) | AnimalApp, a SwiftUI app for iOS | Run the app's API client against a mock server, and write what it needs to a contract |
| [`Provider`](Provider) | AnimalService, a macOS web service built with [Hummingbird][hummingbird] | Start the real service and check that it honours the contract |
| [`Pacts`](Pacts) | The contract, written by the consumer's tests | |

The two projects share the contract through the `Pacts` folder to keep things simple. Real projects usually live in separate repositories and share it through a [Pact Broker][pact-broker].

> [!NOTE]
> The code shows how to use pact-swift with as little else as possible. It isn't a template for a production app or service.

## Requirements

- A Mac with Apple silicon
- Xcode 26 or later

## Run the tests

**1. Consumer:** open `Consumer/AnimalApp.xcodeproj`, choose an iPhone simulator and press ⌘U. This rewrites `Pacts/AnimalApp-AnimalService.json`.

**2. Provider:** check the service against that contract:

```sh
cd Provider
swift test --disable-swift-testing
```

The test uses XCTest. Without the option, `swift test` also looks for Swift Testing tests, and ends by reporting that it ran 0 of them.

## See a contract break

In `Provider/Sources/AnimalService/Routes.swift`, change `.created` to `.ok`, then run the provider's test again. The service still works, but the test fails because AnimalApp relies on getting a 201.

## Run the app and the service together

Start the service, then run AnimalApp in a simulator:

```sh
cd Provider
swift run
```

## Older examples

The projects in [`Legacy`](Legacy) use the previous version, `surpher/PactSwift` 1.x and earlier. They are kept for reference and aren't maintained.

## Licence

[MIT](LICENSE.md)

[pact-swift]: https://github.com/pact-foundation/pact-swift
[hummingbird]: https://github.com/hummingbird-project/hummingbird
[pact-broker]: https://docs.pact.io/pact_broker
