import Foundation
import SwiftData

/// Static helper for accessing component data from intents and widgets
/// without needing the app's @Observable ComponentDataStore.
public enum ComponentDataAccess: Sendable {

    public static func getValue(
        componentId: UUID,
        key: String,
        in context: ModelContext
    ) -> String? {
        let descriptor = FetchDescriptor<ComponentData>(
            predicate: #Predicate { $0.componentId == componentId && $0.key == key }
        )
        return (try? context.fetch(descriptor))?.first?.value
    }

    public static func setValue(
        componentId: UUID,
        key: String,
        value: String,
        in context: ModelContext
    ) {
        let descriptor = FetchDescriptor<ComponentData>(
            predicate: #Predicate { $0.componentId == componentId && $0.key == key }
        )
        if let existing = (try? context.fetch(descriptor))?.first {
            existing.value = value
            existing.updatedAt = Date()
        } else {
            let data = ComponentData(componentId: componentId, key: key, value: value)
            context.insert(data)
        }
        try? context.save()
    }

    // MARK: - Typed accessors

    public static func getInt(
        componentId: UUID,
        key: String,
        in context: ModelContext
    ) -> Int? {
        guard let str = getValue(componentId: componentId, key: key, in: context) else {
            return nil
        }
        return Int(str)
    }

    public static func getBool(
        componentId: UUID,
        key: String,
        in context: ModelContext
    ) -> Bool {
        getValue(componentId: componentId, key: key, in: context) == "true"
    }

    public static func setInt(
        componentId: UUID,
        key: String,
        value: Int,
        in context: ModelContext
    ) {
        setValue(componentId: componentId, key: key, value: String(value), in: context)
    }

    public static func setBool(
        componentId: UUID,
        key: String,
        value: Bool,
        in context: ModelContext
    ) {
        setValue(componentId: componentId, key: key, value: value ? "true" : "false", in: context)
    }

    // MARK: - Component queries

    public static func components(
        ofType type: ComponentType,
        in context: ModelContext
    ) -> [Component] {
        let typeRaw = type.rawValue
        let descriptor = FetchDescriptor<Component>(
            predicate: #Predicate { $0.typeRaw == typeRaw }
        )
        return (try? context.fetch(descriptor)) ?? []
    }
}
