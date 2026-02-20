import Testing
@testable import TinkerCore

@Suite struct TinkerCoreTests {
    @Test func componentTypeDisplayNames() {
        #expect(ComponentType.text.displayName == "Text")
        #expect(ComponentType.counter.displayName == "Counter")
        #expect(ComponentType.habitTracker.displayName == "Habit Tracker")
    }

    @Test func componentTypeCategories() {
        #expect(ComponentType.text.category == .display)
        #expect(ComponentType.counter.category == .input)
        #expect(ComponentType.timer.category == .time)
        #expect(ComponentType.checklist.category == .tracking)
        #expect(ComponentType.divider.category == .layout)
    }

    @Test func themeConfigurationCoding() {
        let config = ThemeConfiguration(paletteId: "midnight", fontPairId: "mono", density: .compact)
        let data = config.encoded()
        let decoded = ThemeConfiguration.decoded(from: data)
        #expect(decoded.paletteId == "midnight")
        #expect(decoded.fontPairId == "mono")
        #expect(decoded.density == .compact)
    }

    @Test func paletteLibrary() {
        #expect(PaletteLibrary.all.count == 10)
        #expect(PaletteLibrary.palette(for: "paper").name == "Paper")
        #expect(PaletteLibrary.palette(for: "nonexistent").id == "paper")
    }

    @Test func fontPairingLibrary() {
        #expect(FontPairingLibrary.all.count == 4)
        #expect(FontPairingLibrary.pairing(for: "mono").name == "Mono")
    }

    @Test func starterTemplates() {
        #expect(StarterTemplateLibrary.all.count == 10)
        for template in StarterTemplateLibrary.all {
            #expect(!template.components.isEmpty)
            #expect(!template.name.isEmpty)
        }
    }
}
