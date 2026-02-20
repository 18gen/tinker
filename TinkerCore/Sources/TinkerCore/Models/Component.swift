import Foundation
import SwiftData

@Model
public final class Component {
    public var id: UUID
    public var typeRaw: String
    public var sortOrder: Int
    public var columnSpan: Int
    public var rowSpan: Int
    public var label: String?
    public var properties: Data
    public var styleData: Data
    public var bindingsData: Data?
    public var page: Page?

    // Block layout: Notion-style row grouping
    public var rowGroupId: String?       // nil = standalone full-width. Same value = same row.
    public var widthWeight: Double = 1.0 // ratio within group (1.0 = equal share)

    public init(
        type: ComponentType,
        sortOrder: Int = 0,
        columnSpan: Int? = nil,
        rowSpan: Int? = nil,
        label: String? = nil,
        rowGroupId: String? = nil,
        widthWeight: Double = 1.0
    ) {
        self.id = UUID()
        self.typeRaw = type.rawValue
        self.sortOrder = sortOrder
        self.columnSpan = columnSpan ?? type.defaultColumnSpan
        self.rowSpan = rowSpan ?? type.defaultRowSpan
        self.label = label
        self.properties = Data("{}".utf8)
        self.styleData = Data("{}".utf8)
        self.bindingsData = nil
        self.rowGroupId = rowGroupId
        self.widthWeight = widthWeight
    }

    public var type: ComponentType {
        get { ComponentType(rawValue: typeRaw) ?? .text }
        set { typeRaw = newValue.rawValue }
    }

    // MARK: - Property helpers

    public func getProperty<T: Decodable>(_ key: String, as: T.Type) -> T? {
        guard let dict = try? JSONDecoder().decode([String: AnyCodableValue].self, from: properties),
              let value = dict[key] else { return nil }
        let data = try? JSONEncoder().encode(value)
        guard let data else { return nil }
        return try? JSONDecoder().decode(T.self, from: data)
    }

    public func getStringProperty(_ key: String) -> String? {
        guard let dict = try? JSONSerialization.jsonObject(with: properties) as? [String: Any] else { return nil }
        return dict[key] as? String
    }

    public func getIntProperty(_ key: String) -> Int? {
        guard let dict = try? JSONSerialization.jsonObject(with: properties) as? [String: Any] else { return nil }
        return dict[key] as? Int
    }

    public func getDoubleProperty(_ key: String) -> Double? {
        guard let dict = try? JSONSerialization.jsonObject(with: properties) as? [String: Any] else { return nil }
        return dict[key] as? Double
    }

    public func setProperty(_ key: String, value: Any) {
        var dict = (try? JSONSerialization.jsonObject(with: properties) as? [String: Any]) ?? [:]
        dict[key] = value
        if let data = try? JSONSerialization.data(withJSONObject: dict) {
            properties = data
        }
    }

    public func setProperties(_ newProperties: [String: Any]) {
        if let data = try? JSONSerialization.data(withJSONObject: newProperties) {
            properties = data
        }
    }
}

// MARK: - Binding support

public struct BindingConfig: Codable, Sendable {
    public let targetComponentId: UUID
    public let action: BindingAction

    public init(targetComponentId: UUID, action: BindingAction) {
        self.targetComponentId = targetComponentId
        self.action = action
    }
}

public enum BindingAction: String, Codable, Sendable {
    case increment
    case decrement
    case toggle
    case reset
}

extension Component {
    public var bindings: [BindingConfig] {
        get {
            guard let data = bindingsData else { return [] }
            return (try? JSONDecoder().decode([BindingConfig].self, from: data)) ?? []
        }
        set {
            bindingsData = try? JSONEncoder().encode(newValue)
        }
    }
}

// MARK: - AnyCodableValue for flexible property bag

public enum AnyCodableValue: Codable, Sendable {
    case string(String)
    case int(Int)
    case double(Double)
    case bool(Bool)

    public init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        if let v = try? container.decode(Bool.self) { self = .bool(v) }
        else if let v = try? container.decode(Int.self) { self = .int(v) }
        else if let v = try? container.decode(Double.self) { self = .double(v) }
        else if let v = try? container.decode(String.self) { self = .string(v) }
        else { self = .string("") }
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        switch self {
        case .string(let v): try container.encode(v)
        case .int(let v): try container.encode(v)
        case .double(let v): try container.encode(v)
        case .bool(let v): try container.encode(v)
        }
    }
}
