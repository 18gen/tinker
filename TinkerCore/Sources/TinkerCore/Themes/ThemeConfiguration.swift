import Foundation

public struct ThemeConfiguration: Codable, Sendable, Equatable {
    public var paletteId: String
    public var fontPairId: String
    public var density: Density

    public init(paletteId: String, fontPairId: String, density: Density) {
        self.paletteId = paletteId
        self.fontPairId = fontPairId
        self.density = density
    }

    public static let `default` = ThemeConfiguration(
        paletteId: "paper",
        fontPairId: "classic",
        density: .comfortable
    )

    // Backward compat: ignore columnCount if present in old data
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        paletteId = try container.decode(String.self, forKey: .paletteId)
        fontPairId = try container.decode(String.self, forKey: .fontPairId)
        density = try container.decode(Density.self, forKey: .density)
    }

    public func encoded() -> Data {
        (try? JSONEncoder().encode(self)) ?? Data()
    }

    public static func decoded(from data: Data) -> ThemeConfiguration {
        (try? JSONDecoder().decode(ThemeConfiguration.self, from: data)) ?? .default
    }
}

public enum Density: String, Codable, CaseIterable, Sendable {
    case compact
    case comfortable
    case spacious

    public var verticalPadding: CGFloat {
        switch self {
        case .compact: 8
        case .comfortable: 12
        case .spacious: 20
        }
    }

    public var horizontalPadding: CGFloat {
        switch self {
        case .compact: 10
        case .comfortable: 16
        case .spacious: 24
        }
    }

    public var spacing: CGFloat {
        switch self {
        case .compact: 6
        case .comfortable: 10
        case .spacious: 16
        }
    }
}
