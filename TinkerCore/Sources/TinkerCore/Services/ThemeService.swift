import Foundation

public struct ThemeService: Sendable {
    public init() {}

    public func palette(for config: ThemeConfiguration) -> Palette {
        PaletteLibrary.palette(for: config.paletteId)
    }

    public func fontPairing(for config: ThemeConfiguration) -> FontPairing {
        FontPairingLibrary.pairing(for: config.fontPairId)
    }

    public var allPalettes: [Palette] {
        PaletteLibrary.all
    }

    public var allFontPairings: [FontPairing] {
        FontPairingLibrary.all
    }
}
