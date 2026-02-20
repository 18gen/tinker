import SwiftUI
import TinkerCore

struct ProgressBarPieceView: View {
    let component: Component
    let dataStore: ComponentDataStore
    @Environment(\.theme) private var theme

    private var current: Double {
        dataStore.getDouble(componentId: component.id, key: "current") ?? 0
    }

    private var goal: Double {
        component.getDoubleProperty("goal") ?? 100
    }

    private var label: String {
        component.label ?? component.getStringProperty("label") ?? "Progress"
    }

    private var progress: Double {
        guard goal > 0 else { return 0 }
        return min(current / goal, 1.0)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(label)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Spacer()
                Text("\(Int(current))/\(Int(goal))")
                    .font(.caption.monospacedDigit())
                    .foregroundStyle(.secondary)
            }
            ProgressView(value: progress)
                .tint(progress >= 1.0 ? .green : theme.accentColor)
        }
        .padding(8)
    }
}
