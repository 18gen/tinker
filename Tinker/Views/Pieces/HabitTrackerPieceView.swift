import SwiftUI
import TinkerCore

struct HabitTrackerPieceView: View {
    let component: Component
    let dataStore: ComponentDataStore
    @Environment(\.theme) private var theme

    private var label: String {
        component.label ?? component.getStringProperty("label") ?? "Habit"
    }

    private var todayKey: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter.string(from: Date())
    }

    private var isCompletedToday: Bool {
        dataStore.getBool(componentId: component.id, key: todayKey)
    }

    private var streak: Int {
        var count = 0
        let calendar = Calendar.current
        var date = Date()
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"

        if !dataStore.getBool(componentId: component.id, key: formatter.string(from: date)) {
            date = calendar.date(byAdding: .day, value: -1, to: date) ?? date
        }

        while dataStore.getBool(componentId: component.id, key: formatter.string(from: date)) {
            count += 1
            date = calendar.date(byAdding: .day, value: -1, to: date) ?? date
            if count > 365 { break }
        }
        return count
    }

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(label)
                    .font(theme.bodyFont.bold())
                    .foregroundStyle(theme.textColor)
                HStack(spacing: 4) {
                    Image(systemName: "flame.fill")
                        .foregroundStyle(.orange)
                        .font(theme.captionFont)
                    Text("\(streak) day streak")
                        .font(theme.captionFont)
                        .foregroundStyle(theme.textSecondaryColor)
                }
            }
            Spacer()
            Button {
                let newValue = !isCompletedToday
                dataStore.setBool(componentId: component.id, key: todayKey, value: newValue)
            } label: {
                Image(systemName: isCompletedToday ? "checkmark.circle.fill" : "circle")
                    .font(.system(.title, design: theme.fontDesign))
                    .foregroundStyle(isCompletedToday ? .green : theme.textSecondaryColor)
            }
            .buttonStyle(.plain)
        }
        .padding(8)
    }
}
