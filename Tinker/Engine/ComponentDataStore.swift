import Foundation
import SwiftData
import TinkerCore
import WidgetKit

@Observable
final class ComponentDataStore {
    private let modelContext: ModelContext

    init(modelContext: ModelContext) {
        self.modelContext = modelContext
    }

    func getValue(componentId: UUID, key: String) -> String? {
        let descriptor = FetchDescriptor<ComponentData>(
            predicate: #Predicate { $0.componentId == componentId && $0.key == key }
        )
        return (try? modelContext.fetch(descriptor))?.first?.value
    }

    func getInt(componentId: UUID, key: String) -> Int? {
        guard let str = getValue(componentId: componentId, key: key) else { return nil }
        return Int(str)
    }

    func getDouble(componentId: UUID, key: String) -> Double? {
        guard let str = getValue(componentId: componentId, key: key) else { return nil }
        return Double(str)
    }

    func getBool(componentId: UUID, key: String) -> Bool {
        getValue(componentId: componentId, key: key) == "true"
    }

    func setValue(componentId: UUID, key: String, value: String) {
        let descriptor = FetchDescriptor<ComponentData>(
            predicate: #Predicate { $0.componentId == componentId && $0.key == key }
        )
        if let existing = (try? modelContext.fetch(descriptor))?.first {
            existing.value = value
            existing.updatedAt = Date()
        } else {
            let data = ComponentData(componentId: componentId, key: key, value: value)
            modelContext.insert(data)
        }
        try? modelContext.save()
        WidgetCenter.shared.reloadAllTimelines()
    }

    func setInt(componentId: UUID, key: String, value: Int) {
        setValue(componentId: componentId, key: key, value: String(value))
    }

    func setDouble(componentId: UUID, key: String, value: Double) {
        setValue(componentId: componentId, key: key, value: String(value))
    }

    func setBool(componentId: UUID, key: String, value: Bool) {
        setValue(componentId: componentId, key: key, value: value ? "true" : "false")
    }

    func deleteAll(componentId: UUID) {
        let descriptor = FetchDescriptor<ComponentData>(
            predicate: #Predicate { $0.componentId == componentId }
        )
        guard let items = try? modelContext.fetch(descriptor) else { return }
        for item in items {
            modelContext.delete(item)
        }
        try? modelContext.save()
        WidgetCenter.shared.reloadAllTimelines()
    }
}
