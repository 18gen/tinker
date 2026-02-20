import SwiftUI
import TinkerCore

struct ChecklistPieceView: View {
    let component: Component
    let dataStore: ComponentDataStore
    @Environment(\.theme) private var theme

    private var label: String {
        component.label ?? component.getStringProperty("label") ?? "Checklist"
    }

    private var items: [ChecklistItem] {
        guard let json = dataStore.getValue(componentId: component.id, key: "items"),
              let data = json.data(using: .utf8),
              let decoded = try? JSONDecoder().decode([ChecklistItem].self, from: data) else {
            return []
        }
        return decoded
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(label)
                .font(theme.captionFont)
                .foregroundStyle(theme.textSecondaryColor)

            ForEach(items) { item in
                HStack(spacing: 8) {
                    Image(systemName: item.done ? "checkmark.circle.fill" : "circle")
                        .foregroundStyle(item.done ? .green : theme.textSecondaryColor)
                        .onTapGesture { toggleItem(item.id) }
                    Text(item.text)
                        .font(theme.bodyFont)
                        .strikethrough(item.done)
                        .foregroundStyle(item.done ? theme.textSecondaryColor : theme.textColor)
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

    private func toggleItem(_ id: UUID) {
        var current = items
        guard let index = current.firstIndex(where: { $0.id == id }) else { return }
        current[index].done.toggle()
        saveItems(current)
    }

    private func addItem() {
        var current = items
        current.append(ChecklistItem(text: "New item"))
        saveItems(current)
    }

    private func saveItems(_ items: [ChecklistItem]) {
        guard let data = try? JSONEncoder().encode(items),
              let json = String(data: data, encoding: .utf8) else { return }
        dataStore.setValue(componentId: component.id, key: "items", value: json)
    }
}

struct ChecklistItem: Identifiable, Codable {
    var id: UUID
    var text: String
    var done: Bool

    init(text: String, done: Bool = false) {
        self.id = UUID()
        self.text = text
        self.done = done
    }
}
