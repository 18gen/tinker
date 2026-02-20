import SwiftUI
import WidgetKit
import SwiftData
import AppIntents
import TinkerCore

// MARK: - Timeline Provider

struct HabitProvider: AppIntentTimelineProvider {
    func placeholder(in context: Context) -> HabitEntry {
        HabitEntry(
            date: .now,
            label: "Habit",
            isCompletedToday: false,
            streak: 0,
            last7Days: Array(repeating: false, count: 7),
            componentId: nil
        )
    }

    func snapshot(for configuration: HabitWidgetConfigIntent, in context: Context) async -> HabitEntry {
        fetchEntry(for: configuration)
    }

    func timeline(for configuration: HabitWidgetConfigIntent, in context: Context) async -> Timeline<HabitEntry> {
        let entry = fetchEntry(for: configuration)
        // Refresh at midnight so the "today" display updates
        let midnight = Calendar.current.startOfDay(for: Calendar.current.date(byAdding: .day, value: 1, to: .now)!)
        return Timeline(entries: [entry], policy: .after(midnight))
    }

    private func fetchEntry(for configuration: HabitWidgetConfigIntent) -> HabitEntry {
        guard let entity = configuration.habit,
              let uuid = UUID(uuidString: entity.id) else {
            return HabitEntry(
                date: .now,
                label: "Select Habit",
                isCompletedToday: false,
                streak: 0,
                last7Days: Array(repeating: false, count: 7),
                componentId: nil
            )
        }

        guard let container = try? SharedModelContainer.create() else {
            return HabitEntry(
                date: .now,
                label: entity.label,
                isCompletedToday: false,
                streak: 0,
                last7Days: Array(repeating: false, count: 7),
                componentId: entity.id
            )
        }

        let context = ModelContext(container)
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"

        let todayKey = formatter.string(from: Date())
        let isCompletedToday = ComponentDataAccess.getBool(
            componentId: uuid, key: todayKey, in: context
        )

        // Calculate streak
        let streak = calculateStreak(componentId: uuid, context: context, formatter: formatter)

        // Last 7 days
        let calendar = Calendar.current
        var last7: [Bool] = []
        for offset in (0..<7).reversed() {
            let day = calendar.date(byAdding: .day, value: -offset, to: Date())!
            let key = formatter.string(from: day)
            last7.append(ComponentDataAccess.getBool(componentId: uuid, key: key, in: context))
        }

        return HabitEntry(
            date: .now,
            label: entity.label,
            isCompletedToday: isCompletedToday,
            streak: streak,
            last7Days: last7,
            componentId: entity.id
        )
    }

    private func calculateStreak(
        componentId: UUID,
        context: ModelContext,
        formatter: DateFormatter
    ) -> Int {
        let calendar = Calendar.current
        var date = Date()
        var count = 0

        // If today is not done, start checking from yesterday
        if !ComponentDataAccess.getBool(
            componentId: componentId,
            key: formatter.string(from: date),
            in: context
        ) {
            date = calendar.date(byAdding: .day, value: -1, to: date) ?? date
        }

        while ComponentDataAccess.getBool(
            componentId: componentId,
            key: formatter.string(from: date),
            in: context
        ) {
            count += 1
            date = calendar.date(byAdding: .day, value: -1, to: date) ?? date
            if count > 365 { break }
        }

        return count
    }
}

// MARK: - Timeline Entry

struct HabitEntry: TimelineEntry {
    let date: Date
    let label: String
    let isCompletedToday: Bool
    let streak: Int
    let last7Days: [Bool]
    let componentId: String?
}

// MARK: - Widget Views

struct HabitWidgetView: View {
    var entry: HabitEntry
    @Environment(\.widgetFamily) var family

    var body: some View {
        switch family {
        case .systemMedium:
            mediumView
        default:
            smallView
        }
    }

    private var smallView: some View {
        VStack(spacing: 8) {
            HStack {
                Text(entry.label)
                    .font(.headline)
                    .lineLimit(1)
                Spacer()
            }

            HStack(spacing: 4) {
                Image(systemName: "flame.fill")
                    .foregroundStyle(.orange)
                Text("\(entry.streak)")
                    .font(.system(.title2, design: .rounded).bold())
            }

            if let componentId = entry.componentId {
                Button(intent: CompleteHabitIntent(componentId: componentId)) {
                    Image(systemName: entry.isCompletedToday ? "checkmark.circle.fill" : "circle")
                        .font(.title2)
                        .foregroundStyle(entry.isCompletedToday ? .green : .secondary)
                }
                .buttonStyle(.plain)
            }
        }
        .containerBackground(.fill.tertiary, for: .widget)
    }

    private var mediumView: some View {
        HStack {
            VStack(alignment: .leading, spacing: 8) {
                Text(entry.label)
                    .font(.headline)

                HStack(spacing: 4) {
                    Image(systemName: "flame.fill")
                        .foregroundStyle(.orange)
                    Text("\(entry.streak) day streak")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }

                // Last 7 days dots
                HStack(spacing: 6) {
                    ForEach(0..<7, id: \.self) { index in
                        Circle()
                            .fill(entry.last7Days[index] ? Color.green : Color.secondary.opacity(0.3))
                            .frame(width: 10, height: 10)
                    }
                }
            }

            Spacer()

            if let componentId = entry.componentId {
                Button(intent: CompleteHabitIntent(componentId: componentId)) {
                    Image(systemName: entry.isCompletedToday ? "checkmark.circle.fill" : "circle")
                        .font(.largeTitle)
                        .foregroundStyle(entry.isCompletedToday ? .green : .secondary)
                }
                .buttonStyle(.plain)
            }
        }
        .padding()
        .containerBackground(.fill.tertiary, for: .widget)
    }
}

// MARK: - Widget

struct HabitWidget: Widget {
    static let kind = "HabitWidget"

    var body: some WidgetConfiguration {
        AppIntentConfiguration(
            kind: Self.kind,
            intent: HabitWidgetConfigIntent.self,
            provider: HabitProvider()
        ) { entry in
            HabitWidgetView(entry: entry)
        }
        .configurationDisplayName("Habit Tracker")
        .description("Track your daily habits from your Home Screen")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}
