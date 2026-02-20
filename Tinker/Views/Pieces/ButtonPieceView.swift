import SwiftUI
import SwiftData
import TinkerCore

struct ButtonPieceView: View {
    let component: Component
    let dataStore: ComponentDataStore
    @Environment(\.theme) private var theme
    @Environment(\.modelContext) private var modelContext

    private var label: String {
        component.label ?? component.getStringProperty("label") ?? "Button"
    }

    var body: some View {
        Button {
            executeBindings()
        } label: {
            Text(label)
                .font(theme.bodyFont.bold())
                .frame(maxWidth: .infinity)
                .padding(.vertical, 10)
        }
        .buttonStyle(.borderedProminent)
        .padding(8)
    }

    private func executeBindings() {
        for binding in component.bindings {
            switch binding.action {
            case .increment:
                let current = dataStore.getInt(componentId: binding.targetComponentId, key: "count") ?? 0
                dataStore.setInt(componentId: binding.targetComponentId, key: "count", value: current + 1)
            case .decrement:
                let current = dataStore.getInt(componentId: binding.targetComponentId, key: "count") ?? 0
                dataStore.setInt(componentId: binding.targetComponentId, key: "count", value: current - 1)
            case .toggle:
                let current = dataStore.getBool(componentId: binding.targetComponentId, key: "isOn")
                dataStore.setBool(componentId: binding.targetComponentId, key: "isOn", value: !current)
            case .reset:
                dataStore.setValue(componentId: binding.targetComponentId, key: "count", value: "0")
                dataStore.setValue(componentId: binding.targetComponentId, key: "value", value: "0")
            }
        }
    }
}
