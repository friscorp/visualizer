import Foundation

struct Placement: Codable, Identifiable {
    var id: UUID
    var productID: UUID
    var xMeters: Double   // from room origin (top-left corner)
    var zMeters: Double
    var rotationDegrees: Double

    var xInches: Double { xMeters * 39.3701 }
    var zInches: Double { zMeters * 39.3701 }
}

struct Layout: Codable, Identifiable {
    var id: UUID
    var name: String
    var roomID: UUID
    var placements: [Placement]
    var notes: String
    var createdAt: Date
    var updatedAt: Date
}

extension Layout {
    static func empty(name: String, roomID: UUID) -> Layout {
        let now = Date()
        return Layout(
            id: UUID(),
            name: name,
            roomID: roomID,
            placements: [],
            notes: "",
            createdAt: now,
            updatedAt: now
        )
    }
}
