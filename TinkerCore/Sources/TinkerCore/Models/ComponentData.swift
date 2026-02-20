import Foundation
import SwiftData

@Model
public final class ComponentData {
    public var id: UUID
    public var componentId: UUID
    public var key: String
    public var value: String
    public var updatedAt: Date

    public init(componentId: UUID, key: String, value: String) {
        self.id = UUID()
        self.componentId = componentId
        self.key = key
        self.value = value
        self.updatedAt = Date()
    }
}
