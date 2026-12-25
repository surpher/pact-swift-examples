import SwiftUI

struct AnimalListView: View {
    let client: AnimalClient

    @State private var animals: [Animal] = []
    @State private var errorMessage: String?

    var body: some View {
        NavigationStack {
            List(animals) { animal in
                LabeledContent(animal.name, value: animal.species)
            }
            .overlay {
                if let errorMessage {
                    ContentUnavailableView(
                        "Can't load animals",
                        systemImage: "wifi.slash",
                        description: Text(errorMessage)
                    )
                }
            }
            .navigationTitle("Animals")
            .refreshable { await load() }
            .task { await load() }
        }
    }

    private func load() async {
        do {
            animals = try await client.animals()
            errorMessage = nil
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
