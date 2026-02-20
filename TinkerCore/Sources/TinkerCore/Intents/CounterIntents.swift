import AppIntents
import SwiftData
import WidgetKit

// MARK: - Increment Counter

public struct IncrementCounterIntent: AppIntent {
    public static let title: LocalizedStringResource = "Increment Counter"
    public static let description: IntentDescription = "Adds 1 to a Tinker counter"

    @Parameter(title: "Counter ID")
    public var componentId: String

    public init() {}

    public init(componentId: String) {
        self.componentId = componentId
    }

    public func perform() async throws -> some IntentResult {
        guard let uuid = UUID(uuidString: componentId) else { return .result() }
        let container = try SharedModelContainer.create()
        let context = ModelContext(container)
        let current = ComponentDataAccess.getInt(componentId: uuid, key: "count", in: context) ?? 0
        ComponentDataAccess.setInt(componentId: uuid, key: "count", value: current + 1, in: context)
        WidgetCenter.shared.reloadAllTimelines()
        return .result()
    }
}

// MARK: - Decrement Counter

public struct DecrementCounterIntent: AppIntent {
    public static let title: LocalizedStringResource = "Decrement Counter"
    public static let description: IntentDescription = "Subtracts 1 from a Tinker counter"

    @Parameter(title: "Counter ID")
    public var componentId: String

    public init() {}

    public init(componentId: String) {
        self.componentId = componentId
    }

    public func perform() async throws -> some IntentResult {
        guard let uuid = UUID(uuidString: componentId) else { return .result() }
        let container = try SharedModelContainer.create()
        let context = ModelContext(container)
        let current = ComponentDataAccess.getInt(componentId: uuid, key: "count", in: context) ?? 0
        ComponentDataAccess.setInt(componentId: uuid, key: "count", value: current - 1, in: context)
        WidgetCenter.shared.reloadAllTimelines()
        return .result()
    }
}

// MARK: - Widget Configuration

public struct CounterWidgetConfigIntent: WidgetConfigurationIntent {
    public static let title: LocalizedStringResource = "Select Counter"
    public static let description: IntentDescription = "Choose which counter to display"

    @Parameter(title: "Counter")
    public var counter: CounterEntity?

    public init() {}
}
