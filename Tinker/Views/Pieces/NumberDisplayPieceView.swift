import SwiftUI
import TinkerCore

struct NumberDisplayPieceView: View {
    let component: Component
    let dataStore: ComponentDataStore
    @Environment(\.theme) private var theme

    private var value: Double {
        dataStore.getDouble(componentId: component.id, key: "value") ?? 0
    }

    private var label: String {
        component.label ?? component.getStringProperty("label") ?? "Value"
    }

    private var prefix: String {
        component.getStringProperty("prefix") ?? ""
    }

    private var suffix: String {
        component.getStringProperty("suffix") ?? ""
    }

    var body: some View {
        VStack(spacing: 4) {
            Text(label)
                .font(theme.captionFont)
                .foregroundStyle(theme.textSecondaryColor)
            Text("\(prefix)\(formatted)\(suffix)")
                .font(.system(.title2, design: theme.fontDesign).monospacedDigit().bold())
                .foregroundStyle(theme.textColor)
                .contentTransition(.numericText())
        }
        .frame(maxWidth: .infinity, minHeight: 60)
        .padding(8)
    }

    private var formatted: String {
        if value == value.rounded() {
            return String(Int(value))
        }
        return String(format: "%.1f", value)
    }
}
