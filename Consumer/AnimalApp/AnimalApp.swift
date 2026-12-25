import SwiftUI

@main
struct AnimalApp: App {
    var body: some Scene {
        WindowGroup {
            // Start the service in the Provider folder to see real data
            AnimalListView(client: AnimalClient(baseURL: URL(string: "http://127.0.0.1:8080")!))
        }
    }
}
