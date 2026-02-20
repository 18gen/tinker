import Foundation

public struct FontPairing: Sendable, Identifiable {
    public var id: String
    public var name: String
    public var headingFont: String
    public var bodyFont: String
    public var captionFont: String

    public init(id: String, name: String, headingFont: String, bodyFont: String, captionFont: String) {
        self.id = id
        self.name = name
        self.headingFont = headingFont
        self.bodyFont = bodyFont
        self.captionFont = captionFont
    }
}

public enum FontPairingLibrary {
    public static let all: [FontPairing] = [classic, editorial, playful, mono]

    public static func pairing(for id: String) -> FontPairing {
        all.first { $0.id == id } ?? classic
    }

    public static let classic = FontPairing(
        id: "classic", name: "Classic",
        headingFont: ".SF Pro Display",
        bodyFont: ".SF Pro Text",
        captionFont: ".SF Pro Text"
    )

    public static let editorial = FontPairing(
        id: "editorial", name: "Editorial",
        headingFont: "NewYorkLarge-Bold",
        bodyFont: "NewYorkSmall-Regular",
        captionFont: "NewYorkSmall-Regular"
    )

    public static let playful = FontPairing(
        id: "playful", name: "Playful",
        headingFont: ".SF Pro Rounded",
        bodyFont: ".SF Pro Rounded",
        captionFont: ".SF Pro Rounded"
    )

    public static let mono = FontPairing(
        id: "mono", name: "Mono",
        headingFont: ".SF Mono",
        bodyFont: ".SF Mono",
        captionFont: ".SF Mono"
    )
}
