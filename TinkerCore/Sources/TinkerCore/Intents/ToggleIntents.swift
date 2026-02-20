import AppIntents
import SwiftData
import WidgetKit

// MARK: - Toggle Component

public struct ToggleComponentIntent: AppIntent {
    public static let title: LocalizedStringResource = "Toggle Component"
    public static let description: IntentDescription = "Flips a Tinker toggle on or off"

    @Parameter(title: "Toggle ID")
    public var componentId: String

    public init() {}

    public init(componentId: String) {
        self.componentId = componentId
    }

    public func perform() async throws -> some IntentResult {
        guard let uuid = UUID(uuidString: componentId) else { return .result() }
        let container = try SharedModelContainer.create()
        let context = ModelContext(container)
        let current = ComponentDataAccess.getBool(componentId: uuid, key: "isOn", in: context)
        ComponentDataAccess.setBool(componentId: uuid, key: "isOn", value: !current, in: context)
        WidgetCenter.shared.reloadAllTimelines()
        return .result()
    }
}

// MARK: - Widget Configuration

public struct ToggleWidgetConfigIntent: WidgetConfigurationIntent {
    public static let title: LocalizedStringResource = "Select Toggle"
    public static let description: IntentDescription = "Choose which toggle to display"

    @Parameter(title: "Toggle")
    public var toggle: ToggleEntity?

    public init() {}
}
