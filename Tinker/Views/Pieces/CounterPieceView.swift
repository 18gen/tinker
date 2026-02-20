import SwiftUI
import TinkerCore

struct CounterPieceView: View {
    let component: Component
    let dataStore: ComponentDataStore
    private let haptics = HapticService()

    private var count: Int {
        dataStore.getInt(componentId: component.id, key: "count") ?? 0
    }

    private var label: String {
        component.label ?? component.getStringProperty("label") ?? "Counter"
    }

    @Environment(\.theme) private var theme

    var body: some View {
        VStack(spacing: 8) {
            Text(label)
                .font(theme.captionFont)
                .foregroundStyle(theme.textSecondaryColor)
            Text("\(count)")
                .font(.system(.title, design: theme.fontDesign).monospacedDigit().bold())
                .foregroundStyle(theme.textColor)
                .contentTransition(.numericText())
            HStack(spacing: 16) {
                Button {
                    haptics.lightTap()
                    withAnimation {
                        dataStore.setInt(componentId: component.id, key: "count", value: count - 1)
                    }
                } label: {
                    Image(systemName: "minus.circle.fill")
                        .font(.title2)
                }
                Button {
                    haptics.lightTap()
                    withAnimation {
                        dataStore.setInt(componentId: component.id, key: "count", value: count + 1)
                    }
                } label: {
                    Image(systemName: "plus.circle.fill")
                        .font(.title2)
                }
            }
            .buttonStyle(.plain)
        }
        .frame(maxWidth: .infinity, minHeight: 80)
        .padding(8)
    }
}
