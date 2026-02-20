import Foundation
import SwiftData

@Model
public final class Page {
    public var id: UUID
    public var title: String
    public var sortOrder: Int
    public var createdAt: Date
    public var themeData: Data

    @Relationship(deleteRule: .cascade, inverse: \Component.page)
    public var components: [Component]

    public init(
        title: String = "New Page",
        sortOrder: Int = 0,
        theme: ThemeConfiguration = .default
    ) {
        self.id = UUID()
        self.title = title
        self.sortOrder = sortOrder
        self.createdAt = Date()
        self.themeData = theme.encoded()
        self.components = []
    }

    public var theme: ThemeConfiguration {
        get { ThemeConfiguration.decoded(from: themeData) }
        set { themeData = newValue.encoded() }
    }

    public var sortedComponents: [Component] {
        components.sorted { $0.sortOrder < $1.sortOrder }
    }

    public var nextSortOrder: Int {
        (components.map(\.sortOrder).max() ?? -1) + 1
    }
}
