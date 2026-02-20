import SwiftUI
import TinkerCore

@Observable
final class ThemeEnvironment {
    var configuration: ThemeConfiguration

    init(configuration: ThemeConfiguration = .default) {
        self.configuration = configuration
    }

    var palette: Palette {
        PaletteLibrary.palette(for: configuration.paletteId)
    }

    var fontPairing: FontPairing {
        FontPairingLibrary.pairing(for: configuration.fontPairId)
    }

    var density: Density {
        configuration.density
    }

    // MARK: - Colors

    var backgroundColor: Color { Color(hex: palette.background) }
    var surfaceColor: Color { Color(hex: palette.surface) }
    var primaryColor: Color { Color(hex: palette.primary) }
    var secondaryColor: Color { Color(hex: palette.secondary) }
    var accentColor: Color { Color(hex: palette.accent) }
    var textColor: Color { Color(hex: palette.text) }
    var textSecondaryColor: Color { Color(hex: palette.textSecondary) }

    // MARK: - Fonts

    var fontDesign: Font.Design {
        resolveFontDesign(fontPairing.bodyFont)
    }

    var headingFontDesign: Font.Design {
        resolveFontDesign(fontPairing.headingFont)
    }

    func headingFont(level: Int = 1) -> Font {
        let design = headingFontDesign
        switch level {
        case 1: return .system(.largeTitle, design: design).bold()
        case 2: return .system(.title, design: design).bold()
        case 3: return .system(.title2, design: design).bold()
        default: return .system(.title3, design: design).bold()
        }
    }

    var bodyFont: Font {
        .system(.body, design: fontDesign)
    }

    var captionFont: Font {
        .system(.caption, design: resolveFontDesign(fontPairing.captionFont))
    }

    // MARK: - Color Scheme

    var preferredColorScheme: ColorScheme {
        switch configuration.paletteId {
        case "midnight", "neon", "ink": .dark
        default: .light
        }
    }

    private func resolveFontDesign(_ name: String) -> Font.Design {
        if name.contains("Rounded") { return .rounded }
        if name.contains("Mono") { return .monospaced }
        if name.contains("NewYork") { return .serif }
        return .default
    }
}

private struct ThemeEnvironmentKey: EnvironmentKey {
    static let defaultValue = ThemeEnvironment()
}

extension EnvironmentValues {
    var theme: ThemeEnvironment {
        get { self[ThemeEnvironmentKey.self] }
        set { self[ThemeEnvironmentKey.self] = newValue }
    }
}
