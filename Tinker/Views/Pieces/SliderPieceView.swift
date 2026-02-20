import SwiftUI
import TinkerCore

struct SliderPieceView: View {
    let component: Component
    let dataStore: ComponentDataStore
    @Environment(\.theme) private var theme

    private var value: Double {
        dataStore.getDouble(componentId: component.id, key: "value") ?? minValue
    }

    private var minValue: Double {
        component.getDoubleProperty("min") ?? 0
    }

    private var maxValue: Double {
        component.getDoubleProperty("max") ?? 100
    }

    private var label: String {
        component.label ?? component.getStringProperty("label") ?? "Slider"
    }

    var body: some View {
        VStack(spacing: 4) {
            HStack {
                Text(label)
                    .font(theme.captionFont)
                    .foregroundStyle(theme.textSecondaryColor)
                Spacer()
                Text(String(Int(value)))
                    .font(theme.captionFont.monospacedDigit())
                    .foregroundStyle(theme.textSecondaryColor)
            }
            Slider(
                value: Binding(
                    get: { value },
                    set: { dataStore.setDouble(componentId: component.id, key: "value", value: $0) }
                ),
                in: minValue...maxValue
            )
        }
        .padding(8)
    }
}
