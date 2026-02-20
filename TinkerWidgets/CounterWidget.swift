import SwiftUI
import WidgetKit
import SwiftData
import AppIntents
import TinkerCore

// MARK: - Timeline Provider

struct CounterProvider: AppIntentTimelineProvider {
    func placeholder(in context: Context) -> CounterEntry {
        CounterEntry(date: .now, label: "Counter", count: 0, componentId: nil)
    }

    func snapshot(for configuration: CounterWidgetConfigIntent, in context: Context) async -> CounterEntry {
        let entry = fetchEntry(for: configuration)
        return entry
    }

    func timeline(for configuration: CounterWidgetConfigIntent, in context: Context) async -> Timeline<CounterEntry> {
        let entry = fetchEntry(for: configuration)
        return Timeline(entries: [entry], policy: .never)
    }

    private func fetchEntry(for configuration: CounterWidgetConfigIntent) -> CounterEntry {
        guard let entity = configuration.counter,
              let uuid = UUID(uuidString: entity.id) else {
            return CounterEntry(date: .now, label: "Select Counter", count: 0, componentId: nil)
        }

        guard let container = try? SharedModelContainer.create() else {
            return CounterEntry(date: .now, label: entity.label, count: 0, componentId: entity.id)
        }

        let context = ModelContext(container)
        let count = ComponentDataAccess.getInt(componentId: uuid, key: "count", in: context) ?? 0
        return CounterEntry(date: .now, label: entity.label, count: count, componentId: entity.id)
    }
}

// MARK: - Timeline Entry

struct CounterEntry: TimelineEntry {
    let date: Date
    let label: String
    let count: Int
    let componentId: String?
}

// MARK: - Widget Views

struct CounterWidgetView: View {
    var entry: CounterEntry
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
            Text(entry.label)
                .font(.caption)
                .foregroundStyle(.secondary)
            Text("\(entry.count)")
                .font(.system(.largeTitle, design: .rounded).bold())
                .contentTransition(.numericText())
        }
        .containerBackground(.fill.tertiary, for: .widget)
    }

    private var mediumView: some View {
        HStack {
            VStack(alignment: .leading, spacing: 8) {
                Text(entry.label)
                    .font(.headline)
                    .foregroundStyle(.secondary)
                Text("\(entry.count)")
                    .font(.system(.largeTitle, design: .rounded).bold())
                    .contentTransition(.numericText())
            }

            Spacer()

            if let componentId = entry.componentId {
                VStack(spacing: 12) {
                    Button(intent: IncrementCounterIntent(componentId: componentId)) {
                        Image(systemName: "plus.circle.fill")
                            .font(.title)
                    }
                    .buttonStyle(.plain)

                    Button(intent: DecrementCounterIntent(componentId: componentId)) {
                        Image(systemName: "minus.circle.fill")
                            .font(.title)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .padding()
        .containerBackground(.fill.tertiary, for: .widget)
    }
}

// MARK: - Widget

struct CounterWidget: Widget {
    static let kind = "CounterWidget"

    var body: some WidgetConfiguration {
        AppIntentConfiguration(
            kind: Self.kind,
            intent: CounterWidgetConfigIntent.self,
            provider: CounterProvider()
        ) { entry in
            CounterWidgetView(entry: entry)
        }
        .configurationDisplayName("Counter")
        .description("Track a counter from your Home Screen")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}
