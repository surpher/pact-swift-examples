import Hummingbird

@main
struct Server {
    static func main() async throws {
        let store = AnimalStore(animals: [
            Animal(id: 1, name: "Mary", species: "Sheep"),
            Animal(id: 2, name: "Molly", species: "Cow"),
        ])
        let app = Application(
            router: makeRouter(store: store),
            configuration: .init(address: .hostname("127.0.0.1", port: 8080))
        )
        try await app.runService()
    }
}
