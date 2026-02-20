import AppIntents
import SwiftData

// MARK: - Counter Entity

public struct CounterEntity: AppEntity {
    public static let typeDisplayRepresentation = TypeDisplayRepresentation(name: "Counter")
    public static let defaultQuery = CounterEntityQuery()

    public var id: String
    public var label: String

    public var displayRepresentation: DisplayRepresentation {
        DisplayRepresentation(title: "\(label)")
    }

    public init(id: String, label: String) {
        self.id = id
        self.label = label
    }
}

public struct CounterEntityQuery: EntityQuery {
    public init() {}

    public func entities(for identifiers: [String]) async throws -> [CounterEntity] {
        let container = try SharedModelContainer.create()
        let context = ModelContext(container)
        let components = ComponentDataAccess.components(ofType: .counter, in: context)
        return components
            .filter { identifiers.contains($0.id.uuidString) }
            .map { CounterEntity(id: $0.id.uuidString, label: $0.label ?? "Counter") }
    }

    public func suggestedEntities() async throws -> [CounterEntity] {
        let container = try SharedModelContainer.create()
        let context = ModelContext(container)
        let components = ComponentDataAccess.components(ofType: .counter, in: context)
        return components.map {
            CounterEntity(id: $0.id.uuidString, label: $0.label ?? "Counter")
        }
    }
}

// MARK: - Toggle Entity

public struct ToggleEntity: AppEntity {
    public static let typeDisplayRepresentation = TypeDisplayRepresentation(name: "Toggle")
    public static let defaultQuery = ToggleEntityQuery()

    public var id: String
    public var label: String

    public var displayRepresentation: DisplayRepresentation {
        DisplayRepresentation(title: "\(label)")
    }

    public init(id: String, label: String) {
        self.id = id
        self.label = label
    }
}

public struct ToggleEntityQuery: EntityQuery {
    public init() {}

    public func entities(for identifiers: [String]) async throws -> [ToggleEntity] {
        let container = try SharedModelContainer.create()
        let context = ModelContext(container)
        let components = ComponentDataAccess.components(ofType: .toggle, in: context)
        return components
            .filter { identifiers.contains($0.id.uuidString) }
            .map { ToggleEntity(id: $0.id.uuidString, label: $0.label ?? "Toggle") }
    }

    public func suggestedEntities() async throws -> [ToggleEntity] {
        let container = try SharedModelContainer.create()
        let context = ModelContext(container)
        let components = ComponentDataAccess.components(ofType: .toggle, in: context)
        return components.map {
            ToggleEntity(id: $0.id.uuidString, label: $0.label ?? "Toggle")
        }
    }
}

// MARK: - Habit Entity

public struct HabitEntity: AppEntity {
    public static let typeDisplayRepresentation = TypeDisplayRepresentation(name: "Habit")
    public static let defaultQuery = HabitEntityQuery()

    public var id: String
    public var label: String

    public var displayRepresentation: DisplayRepresentation {
        DisplayRepresentation(title: "\(label)")
    }

    public init(id: String, label: String) {
        self.id = id
        self.label = label
    }
}

public struct HabitEntityQuery: EntityQuery {
    public init() {}

    public func entities(for identifiers: [String]) async throws -> [HabitEntity] {
        let container = try SharedModelContainer.create()
        let context = ModelContext(container)
        let components = ComponentDataAccess.components(ofType: .habitTracker, in: context)
        return components
            .filter { identifiers.contains($0.id.uuidString) }
            .map { HabitEntity(id: $0.id.uuidString, label: $0.label ?? "Habit") }
    }

    public func suggestedEntities() async throws -> [HabitEntity] {
        let container = try SharedModelContainer.create()
        let context = ModelContext(container)
        let components = ComponentDataAccess.components(ofType: .habitTracker, in: context)
        return components.map {
            HabitEntity(id: $0.id.uuidString, label: $0.label ?? "Habit")
        }
    }
}
