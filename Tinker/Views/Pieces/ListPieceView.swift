import SwiftUI
import TinkerCore

struct ListPieceView: View {
    let component: Component
    let dataStore: ComponentDataStore
    @Environment(\.theme) private var theme

    private var label: String {
        component.label ?? component.getStringProperty("label") ?? "List"
    }

    private var items: [ListItem] {
        guard let json = dataStore.getValue(componentId: component.id, key: "items"),
              let data = json.data(using: .utf8),
              let decoded = try? JSONDecoder().decode([ListItem].self, from: data) else {
            return []
        }
        return decoded
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(label)
                .font(theme.captionFont)
                .foregroundStyle(theme.textSecondaryColor)

            ForEach(Array(items.enumerated()), id: \.element.id) { index, item in
                HStack(spacing: 8) {
                    Text("\(index + 1).")
                        .font(theme.captionFont)
                        .foregroundStyle(theme.textSecondaryColor)
                        .frame(width: 20, alignment: .trailing)
                    Text(item.text)
                        .font(theme.bodyFont)
                        .foregroundStyle(theme.textColor)
                }
            }

            Button {
                addItem()
            } label: {
                Label("Add Item", systemImage: "plus")
                    .font(theme.captionFont)
            }
            .buttonStyle(.plain)
            .foregroundStyle(theme.textSecondaryColor)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(8)
    }

    private func addItem() {
        var current = items
        current.append(ListItem(text: "New item"))
        saveItems(current)
    }

    private func saveItems(_ items: [ListItem]) {
        guard let data = try? JSONEncoder().encode(items),
              let json = String(data: data, encoding: .utf8) else { return }
        dataStore.setValue(componentId: component.id, key: "items", value: json)
    }
}

struct ListItem: Identifiable, Codable {
    var id: UUID
    var text: String

    init(text: String) {
        self.id = UUID()
        self.text = text
    }
}
