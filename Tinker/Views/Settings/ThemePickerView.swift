import SwiftUI
import SwiftData
import TinkerCore

struct ThemePickerView: View {
    @Bindable var page: Page
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext

    private var theme: ThemeConfiguration {
        get { page.theme }
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Color Palette") {
                    ForEach(PaletteLibrary.all) { palette in
                        Button {
                            var config = page.theme
                            config.paletteId = palette.id
                            page.theme = config
                            try? modelContext.save()
                        } label: {
                            HStack(spacing: 12) {
                                // Color swatches
                                HStack(spacing: 2) {
                                    Circle().fill(Color(hex: palette.background)).frame(width: 20, height: 20)
                                    Circle().fill(Color(hex: palette.primary)).frame(width: 20, height: 20)
                                    Circle().fill(Color(hex: palette.accent)).frame(width: 20, height: 20)
                                }
                                Text(palette.name)
                                    .foregroundStyle(.primary)
                                Spacer()
                                if theme.paletteId == palette.id {
                                    Image(systemName: "checkmark")
                                        .foregroundStyle(.tint)
                                }
                            }
                        }
                    }
                }

                Section("Font") {
                    ForEach(FontPairingLibrary.all) { pairing in
                        Button {
                            var config = page.theme
                            config.fontPairId = pairing.id
                            page.theme = config
                            try? modelContext.save()
                        } label: {
                            HStack {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(pairing.name)
                                        .foregroundStyle(.primary)
                                    Text("Aa Bb Cc 123")
                                        .font(.system(.caption, design: fontDesign(pairing.bodyFont)))
                                        .foregroundStyle(.secondary)
                                }
                                Spacer()
                                if theme.fontPairId == pairing.id {
                                    Image(systemName: "checkmark")
                                        .foregroundStyle(.tint)
                                }
                            }
                        }
                    }
                }

                Section("Layout") {
                    Picker("Spacing", selection: Binding(
                        get: { page.theme.density },
                        set: {
                            var config = page.theme
                            config.density = $0
                            page.theme = config
                            try? modelContext.save()
                        }
                    )) {
                        ForEach(Density.allCases, id: \.rawValue) { density in
                            Text(density.rawValue.capitalized).tag(density)
                        }
                    }
                    .pickerStyle(.segmented)
                }
            }
            .navigationTitle("Theme")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }

    private func fontDesign(_ name: String) -> Font.Design {
        if name.contains("Rounded") { return .rounded }
        if name.contains("Mono") { return .monospaced }
        if name.contains("NewYork") { return .serif }
        return .default
    }
}
