import Foundation

struct Dimensions: Codable, Equatable {
    var widthMeters: Double
    var depthMeters: Double
    var heightMeters: Double

    var widthInches: Double { widthMeters * 39.3701 }
    var depthInches: Double { depthMeters * 39.3701 }
    var heightInches: Double { heightMeters * 39.3701 }
}

enum FeatureKind: String, Codable, CaseIterable {
    case wall, door, window, opening
}

struct RoomFeature: Codable, Identifiable {
    var id: UUID
    var kind: FeatureKind
    var widthMeters: Double
    var heightMeters: Double
    var positionX: Double  // world-space center X (meters)
    var positionZ: Double  // world-space center Z (meters)
    var rotationY: Double  // radians around Y axis

    var widthInches: Double { widthMeters * 39.3701 }
    var heightInches: Double { heightMeters * 39.3701 }
}

struct Room: Codable, Identifiable, Hashable {
    var id: UUID
    var name: String
    var dimensions: Dimensions
    var features: [RoomFeature]
    var scanDate: Date
    var constraints: [String]

    static func == (lhs: Room, rhs: Room) -> Bool { lhs.id == rhs.id }
    func hash(into hasher: inout Hasher) { hasher.combine(id) }
}

extension Room {
    // Pre-built mock for Simulator / testing
    static func mock() -> Room {
        Room(
            id: UUID(),
            name: "Office / Guest Room",
            // 13 ft × 11 ft × 8 ft ceiling
            dimensions: Dimensions(widthMeters: 3.9624, depthMeters: 3.3528, heightMeters: 2.4384),
            features: [
                RoomFeature(id: UUID(), kind: .window,
                            widthMeters: 1.22, heightMeters: 1.07,
                            positionX: 0, positionZ: -1.68, rotationY: 0),
                RoomFeature(id: UUID(), kind: .door,
                            widthMeters: 0.91, heightMeters: 2.03,
                            positionX: 1.83, positionZ: 0, rotationY: .pi / 2),
                RoomFeature(id: UUID(), kind: .opening,
                            widthMeters: 1.22, heightMeters: 2.03,
                            positionX: -1.98, positionZ: 0, rotationY: .pi / 2)
            ],
            scanDate: Date(),
            constraints: [
                "Queen Murphy bed preferred",
                "Room is office 95% of time",
                "Closet access must stay clear",
                "Existing desk: 53\" × 29\""
            ]
        )
    }
}
