import Hummingbird

struct Animal: ResponseEncodable {
    let id: Int
    let name: String
    let species: String
}

struct NewAnimal: Decodable {
    let name: String
    let species: String
}

/// Keeps the animals in memory, in place of a database
actor AnimalStore {
    private(set) var animals: [Animal]

    init(animals: [Animal] = []) {
        self.animals = animals
    }

    func animal(id: Int) -> Animal? {
        animals.first { $0.id == id }
    }

    func add(_ new: NewAnimal) -> Animal {
        let id = (animals.map(\.id).max() ?? 0) + 1
        let animal = Animal(id: id, name: new.name, species: new.species)
        animals.append(animal)
        return animal
    }

    func replaceAll(with animals: [Animal]) {
        self.animals = animals
    }
}
