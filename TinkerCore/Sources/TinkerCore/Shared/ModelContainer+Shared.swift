import Foundation
import SwiftData

public enum SharedModelContainer {
    public static let appGroupIdentifier = "group.com.genichihashi.tinker"

    public static func create() throws -> ModelContainer {
        let schema = Schema([
            Page.self,
            Component.self,
            ComponentData.self,
        ])

        let containerURL = FileManager.default.containerURL(
            forSecurityApplicationGroupIdentifier: appGroupIdentifier
        )

        let storeURL: URL
        if let containerURL {
            storeURL = containerURL.appendingPathComponent("tinker.store")
        } else {
            storeURL = URL.applicationSupportDirectory.appendingPathComponent("tinker.store")
        }

        let config = ModelConfiguration(
            "Tinker",
            schema: schema,
            url: storeURL
        )

        return try ModelContainer(for: schema, configurations: [config])
    }
}

public enum DefaultPageBootstrap {
    @MainActor
    public static func ensureDefaultPage(in container: ModelContainer) {
        let context = container.mainContext
        let descriptor = FetchDescriptor<Page>()
        let count = (try? context.fetchCount(descriptor)) ?? 0

        guard count == 0 else { return }

        let page = Page(title: "My Page", sortOrder: 0)
        context.insert(page)
        try? context.save()
    }
}
