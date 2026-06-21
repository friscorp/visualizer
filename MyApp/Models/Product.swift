import Foundation

struct ProductDimensions: Codable, Equatable {
    var widthMeters: Double
    var depthMeters: Double
    var heightMeters: Double
    var depthOpenMeters: Double?  // fold-out depth (e.g. Murphy bed when open)

    var widthInches: Double { widthMeters * 39.3701 }
    var depthInches: Double { depthMeters * 39.3701 }
    var heightInches: Double { heightMeters * 39.3701 }

    static func fromInches(width: Double, depth: Double, height: Double,
                           depthOpen: Double? = nil) -> ProductDimensions {
        ProductDimensions(
            widthMeters: width / 39.3701,
            depthMeters: depth / 39.3701,
            heightMeters: height / 39.3701,
            depthOpenMeters: depthOpen.map { $0 / 39.3701 }
        )
    }
}

struct Product: Codable, Identifiable {
    var id: UUID
    var name: String
    var retailer: String
    var sourceURL: String
    var priceUSD: Double?
    var dimensions: ProductDimensions
    var styleTags: [String]
    var imageURLs: [String]
    // 0–1; values below 0.8 should show a warning in the UI
    var dimensionConfidence: Double
    var sourceNotes: [String]
    var isManuallyEntered: Bool
    var createdAt: Date
}

extension Product {
    // Creates a hand-typed product from inch dimensions
    static func manual(name: String, widthIn: Double, depthIn: Double, heightIn: Double) -> Product {
        Product(
            id: UUID(),
            name: name,
            retailer: "",
            sourceURL: "",
            priceUSD: nil,
            dimensions: .fromInches(width: widthIn, depth: depthIn, height: heightIn),
            styleTags: [],
            imageURLs: [],
            dimensionConfidence: 1.0,
            sourceNotes: ["Manually entered"],
            isManuallyEntered: true,
            createdAt: Date()
        )
    }
}
