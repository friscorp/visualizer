import Foundation
import Observation

@Observable
final class RoomStore {
    var rooms: [Room] = []
    var products: [Product] = []
    var layouts: [Layout] = []

    private let roomsURL: URL
    private let productsURL: URL
    private let layoutsURL: URL

    init() {
        let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        roomsURL = docs.appendingPathComponent("rooms.json")
        productsURL = docs.appendingPathComponent("products.json")
        layoutsURL = docs.appendingPathComponent("layouts.json")
        load()
    }

    // MARK: - Room

    func add(room: Room) {
        rooms.append(room)
        save()
    }

    func update(room: Room) {
        guard let idx = rooms.firstIndex(where: { $0.id == room.id }) else { return }
        rooms[idx] = room
        save()
    }

    func delete(room: Room) {
        rooms.removeAll { $0.id == room.id }
        layouts.removeAll { $0.roomID == room.id }
        save()
    }

    // MARK: - Product

    func add(product: Product) {
        products.append(product)
        save()
    }

    func update(product: Product) {
        guard let idx = products.firstIndex(where: { $0.id == product.id }) else { return }
        products[idx] = product
        save()
    }

    func product(id: UUID) -> Product? {
        products.first { $0.id == id }
    }

    // MARK: - Layout

    func add(layout: Layout) {
        layouts.append(layout)
        save()
    }

    func update(layout: Layout) {
        guard let idx = layouts.firstIndex(where: { $0.id == layout.id }) else { return }
        layouts[idx] = layout
        save()
    }

    func layouts(for roomID: UUID) -> [Layout] {
        layouts.filter { $0.roomID == roomID }
    }

    // MARK: - Persistence

    private func save() {
        write(rooms, to: roomsURL)
        write(products, to: productsURL)
        write(layouts, to: layoutsURL)
    }

    private func load() {
        rooms = read([Room].self, from: roomsURL) ?? []
        products = read([Product].self, from: productsURL) ?? []
        layouts = read([Layout].self, from: layoutsURL) ?? []
    }

    private let encoder: JSONEncoder = {
        let e = JSONEncoder()
        e.dateEncodingStrategy = .iso8601
        e.outputFormatting = .prettyPrinted
        return e
    }()

    private let decoder: JSONDecoder = {
        let d = JSONDecoder()
        d.dateDecodingStrategy = .iso8601
        return d
    }()

    private func write<T: Encodable>(_ value: T, to url: URL) {
        guard let data = try? encoder.encode(value) else { return }
        try? data.write(to: url, options: .atomic)
    }

    private func read<T: Decodable>(_ type: T.Type, from url: URL) -> T? {
        guard let data = try? Data(contentsOf: url) else { return nil }
        return try? decoder.decode(type, from: data)
    }
}
