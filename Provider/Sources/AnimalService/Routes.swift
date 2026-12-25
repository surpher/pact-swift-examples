import Hummingbird

func makeRouter(store: AnimalStore) -> Router<BasicRequestContext> {
    let router = Router()

    router.get("/animals") { _, _ in
        await store.animals
    }

    router.get("/animals/:id") { _, context in
        let id = try context.parameters.require("id", as: Int.self)
        guard let animal = await store.animal(id: id) else {
            throw HTTPError(.notFound)
        }
        return animal
    }

    router.post("/animals") { request, context in
        let new = try await request.decode(as: NewAnimal.self, context: context)
        let animal = await store.add(new)
        return EditedResponse(status: .created, response: animal)
    }

    return router
}
