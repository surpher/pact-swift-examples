import PactSwift
import XCTest

@testable import AnimalApp

/// Each test describes one request the app makes and the response it needs. Pact starts a mock
/// server that behaves that way, and the test calls it with the app's real client. When a test
/// passes, its interaction is added to the contract in the Pacts folder.
final class AnimalClientPactTests: XCTestCase {

    /// The Pacts folder at the top of this repository, where the Provider example reads the contract
    private static let pactDirectory = URL(filePath: #filePath)
        .deletingLastPathComponent() // AnimalAppTests
        .deletingLastPathComponent() // Consumer
        .deletingLastPathComponent()
        .appending(path: "Pacts")

    override class func setUp() {
        super.setUp()
        // Pact adds to an existing file, so start afresh to drop interactions that no longer have a test
        try? FileManager.default.removeItem(at: pactDirectory.appending(path: "AnimalApp-AnimalService.json"))
    }

    // MARK: - Tests

    func testListsAnimals() async throws {
        let builder = try makeBuilder()

        try builder
            .uponReceiving("a request for all animals")
            .given("some animals exist")
            .withRequest(method: .GET, path: "/animals")
            .willRespond(with: 200) { response in
                // The provider has to return at least one animal of this shape. The values can differ.
                try response.jsonBody(
                    .eachLike([
                        "id": .integer(1),
                        "name": .like("Mary"),
                        "species": .like("Sheep"),
                    ])
                )
            }

        try await builder.verify { context in
            let animals = try await AnimalClient(baseURL: context.mockServerURL).animals()

            XCTAssertEqual(animals, [Animal(id: 1, name: "Mary", species: "Sheep")])
        }
    }

    func testGetsAnAnimal() async throws {
        let builder = try makeBuilder()

        try builder
            .uponReceiving("a request for an animal")
            .given("an animal with id 1 exists")
            .withRequest(method: .GET, path: "/animals/1")
            .willRespond(with: 200) { response in
                try response.jsonBody(
                    .like([
                        "id": .equals(1), // has to be the animal we asked for
                        "name": .like("Mary"),
                        "species": .like("Sheep"),
                    ])
                )
            }

        try await builder.verify { context in
            let animal = try await AnimalClient(baseURL: context.mockServerURL).animal(id: 1)

            XCTAssertEqual(animal, Animal(id: 1, name: "Mary", species: "Sheep"))
        }
    }

    func testReportsAMissingAnimal() async throws {
        let builder = try makeBuilder()

        try builder
            .uponReceiving("a request for an animal that does not exist")
            .given("no animals exist")
            .withRequest(method: .GET, path: "/animals/99")
            .willRespond(with: 404)

        try await builder.verify { context in
            do {
                _ = try await AnimalClient(baseURL: context.mockServerURL).animal(id: 99)
                XCTFail("Expected an error")
            } catch {
                XCTAssertEqual(error as? AnimalClient.Error, .notFound)
            }
        }
    }

    func testAddsAnAnimal() async throws {
        let builder = try makeBuilder()

        try builder
            .uponReceiving("a request to add an animal")
            .withRequest(method: .POST, path: "/animals") { request in
                try request.jsonBody(
                    .like([
                        "name": .like("Dolly"),
                        "species": .like("Sheep"),
                    ])
                )
            }
            .willRespond(with: 201) { response in
                try response.jsonBody(
                    .like([
                        "id": .integer(2),
                        "name": .equals("Dolly"),
                        "species": .equals("Sheep"),
                    ])
                )
            }

        try await builder.verify { context in
            let animal = try await AnimalClient(baseURL: context.mockServerURL)
                .addAnimal(name: "Dolly", species: "Sheep")

            XCTAssertEqual(animal, Animal(id: 2, name: "Dolly", species: "Sheep"))
        }
    }

    // MARK: - Helpers

    private func makeBuilder() throws -> PactBuilder {
        PactBuilder(
            pact: try Pact(consumer: "AnimalApp", provider: "AnimalService").withSpecification(.v4),
            config: PactBuilder.Config(pactDirectory: Self.pactDirectory.path())
        )
    }
}
