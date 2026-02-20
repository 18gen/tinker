import AppIntents
import Foundation
import SwiftData
import WidgetKit

// MARK: - Complete Habit

public struct CompleteHabitIntent: AppIntent {
    public static let title: LocalizedStringResource = "Complete Habit"
    public static let description: IntentDescription = "Marks a Tinker habit as complete for today"

    @Parameter(title: "Habit ID")
    public var componentId: String

    public init() {}

    public init(componentId: String) {
        self.componentId = componentId
    }

    public func perform() async throws -> some IntentResult {
        guard let uuid = UUID(uuidString: componentId) else { return .result() }
        let container = try SharedModelContainer.create()
        let context = ModelContext(container)
        let todayKey = Self.todayKey()
        let current = ComponentDataAccess.getBool(componentId: uuid, key: todayKey, in: context)
        ComponentDataAccess.setBool(componentId: uuid, key: todayKey, value: !current, in: context)
        WidgetCenter.shared.reloadAllTimelines()
        return .result()
    }

    static func todayKey() -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter.string(from: Date())
    }
}

// MARK: - Widget Configuration

public struct HabitWidgetConfigIntent: WidgetConfigurationIntent {
    public static let title: LocalizedStringResource = "Select Habit"
    public static let description: IntentDescription = "Choose which habit tracker to display"

    @Parameter(title: "Habit")
    public var habit: HabitEntity?

    public init() {}
}
