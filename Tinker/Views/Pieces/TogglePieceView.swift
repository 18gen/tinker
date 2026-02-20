import SwiftUI
import TinkerCore

struct TogglePieceView: View {
    let component: Component
    let dataStore: ComponentDataStore
    @Environment(\.theme) private var theme

    private var isOn: Bool {
        dataStore.getBool(componentId: component.id, key: "isOn")
    }

    private var label: String {
        component.label ?? component.getStringProperty("label") ?? "Toggle"
    }

    var body: some View {
        Toggle(isOn: Binding(
            get: { isOn },
            set: { dataStore.setBool(componentId: component.id, key: "isOn", value: $0) }
        )) {
            Text(label)
                .font(theme.bodyFont)
                .foregroundStyle(theme.textColor)
        }
        .padding(8)
    }
}
