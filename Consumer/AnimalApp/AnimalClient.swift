import Foundation

struct Animal: Codable, Equatable, Identifiable, Sendable {
    let id: Int
    let name: String
    let species: String
}

/// The code under contract: everything the app knows about AnimalService is in here.
struct AnimalClient: Sendable {
    enum Error: Swift.Error, Equatable {
        case notFound
        case unexpectedStatus(Int)
    }

    let baseURL: URL

    func animals() async throws -> [Animal] {
        try await send(request(path: "animals"), expecting: 200)
    }

    func animal(id: Int) async throws -> Animal {
        try await send(request(path: "animals/\(id)"), expecting: 200)
    }

    func addAnimal(name: String, species: String) async throws -> Animal {
        var request = request(path: "animals")
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try JSONEncoder().encode(["name": name, "species": species])
        return try await send(request, expecting: 201)
    }

    private func request(path: String) -> URLRequest {
        var request = URLRequest(url: baseURL.appending(path: path))
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        return request
    }

    private func send<T: Decodable>(_ request: URLRequest, expecting expectedStatus: Int) async throws -> T {
        let (data, response) = try await URLSession.shared.data(for: request)

        switch (response as? HTTPURLResponse)?.statusCode ?? 0 {
        case expectedStatus:
            return try JSONDecoder().decode(T.self, from: data)
        case 404:
            throw Error.notFound
        case let status:
            throw Error.unexpectedStatus(status)
        }
    }
}
