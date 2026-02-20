import SwiftUI
import WidgetKit
import SwiftData
import AppIntents
import TinkerCore

// MARK: - Timeline Provider

struct ToggleProvider: AppIntentTimelineProvider {
    func placeholder(in context: Context) -> ToggleEntry {
        ToggleEntry(date: .now, label: "Toggle", isOn: false, componentId: nil)
    }

    func snapshot(for configuration: ToggleWidgetConfigIntent, in context: Context) async -> ToggleEntry {
        fetchEntry(for: configuration)
    }

    func timeline(for configuration: ToggleWidgetConfigIntent, in context: Context) async -> Timeline<ToggleEntry> {
        let entry = fetchEntry(for: configuration)
        return Timeline(entries: [entry], policy: .never)
    }

    private func fetchEntry(for configuration: ToggleWidgetConfigIntent) -> ToggleEntry {
        guard let entity = configuration.toggle,
              let uuid = UUID(uuidString: entity.id) else {
            return ToggleEntry(date: .now, label: "Select Toggle", isOn: false, componentId: nil)
        }

        guard let container = try? SharedModelContainer.create() else {
            return ToggleEntry(date: .now, label: entity.label, isOn: false, componentId: entity.id)
        }

        let context = ModelContext(container)
        let isOn = ComponentDataAccess.getBool(componentId: uuid, key: "isOn", in: context)
        return ToggleEntry(date: .now, label: entity.label, isOn: isOn, componentId: entity.id)
    }
}

// MARK: - Timeline Entry

struct ToggleEntry: TimelineEntry {
    let date: Date
    let label: String
    let isOn: Bool
    let componentId: String?
}

// MARK: - Widget View

struct ToggleWidgetView: View {
    var entry: ToggleEntry

    var body: some View {
        VStack(spacing: 12) {
            Text(entry.label)
                .font(.headline)
                .foregroundStyle(.secondary)

            if let componentId = entry.componentId {
                Button(intent: ToggleComponentIntent(componentId: componentId)) {
                    Image(systemName: entry.isOn ? "checkmark.circle.fill" : "circle")
                        .font(.system(.largeTitle))
                        .foregroundStyle(entry.isOn ? .green : .secondary)
                }
                .buttonStyle(.plain)
            } else {
                Image(systemName: "circle")
                    .font(.system(.largeTitle))
                    .foregroundStyle(.secondary)
            }

            Text(entry.isOn ? "On" : "Off")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .containerBackground(.fill.tertiary, for: .widget)
    }
}

// MARK: - Widget

struct ToggleWidget: Widget {
    static let kind = "ToggleWidget"

    var body: some WidgetConfiguration {
        AppIntentConfiguration(
            kind: Self.kind,
            intent: ToggleWidgetConfigIntent.self,
            provider: ToggleProvider()
        ) { entry in
            ToggleWidgetView(entry: entry)
        }
        .configurationDisplayName("Toggle")
        .description("Control a toggle from your Home Screen")
        .supportedFamilies([.systemSmall])
    }
}
