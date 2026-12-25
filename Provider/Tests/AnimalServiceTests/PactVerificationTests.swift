import Foundation
import Hummingbird
import HummingbirdTesting
import PactSwift
import XCTest

@testable import AnimalService

/// Runs the real service and replays every request in the contract against it, checking that the
/// responses are what the consumer said it needs.
final class PactVerificationTests: XCTestCase {

    /// Written by the tests in the Consumer example
    private static let pactFile = URL(filePath: #filePath)
        .deletingLastPathComponent() // AnimalServiceTests
        .deletingLastPathComponent() // Tests
        .deletingLastPathComponent() // Provider
        .deletingLastPathComponent()
        .appending(path: "Pacts/AnimalApp-AnimalService.json")

    func testHonoursTheContractWithAnimalApp() async throws {
        let store = AnimalStore()
        let router = makeRouter(store: store)
        addProviderStates(to: router, store: store)

        try await Application(router: router).test(.live) { client in
            let port = try XCTUnwrap(client.port)
            let result = await Self.verify(port: port)

            // On failure, the test log lists each mismatch
            guard case .success = result else {
                return XCTFail("AnimalService does not honour the contract with AnimalApp")
            }
        }
    }

    // MARK: - Provider states

    /// Before each request, Pact posts the state named in the consumer's `.given(...)` to this route
    private func addProviderStates(to router: Router<BasicRequestContext>, store: AnimalStore) {
        struct StateChange: Decodable {
            let state: String
            let action: String
        }

        router.post("/pact/provider-states") { request, context -> HTTPResponse.Status in
            let change = try await request.decode(as: StateChange.self, context: context)
            guard change.action == "setup" else { return .ok }

            switch change.state {
            case "some animals exist", "an animal with id 1 exists":
                await store.replaceAll(with: [Animal(id: 1, name: "Shaun", species: "Sheep")])
            case "", "no animals exist":
                await store.replaceAll(with: [])
            default:
                throw HTTPError(.badRequest, message: "Unknown provider state: \(change.state)")
            }
            return .ok
        }
    }

    // MARK: - Helpers

    /// `ProviderVerifier` blocks its thread until it is done, so keep it off the ones the service needs
    private static func verify(port: Int) async -> Result<Bool, ProviderVerifier.VerificationError> {
        await withCheckedContinuation { continuation in
            DispatchQueue.global().async {
                let options = ProviderVerifier.Options(
                    provider: .init(url: URL(string: "http://localhost"), port: port),
                    pactsSource: .files([pactFile.path()]),
                    stateChangeURL: URL(string: "http://localhost:\(port)/pact/provider-states")
                )
                continuation.resume(returning: ProviderVerifier().verify(options: options))
            }
        }
    }
}
