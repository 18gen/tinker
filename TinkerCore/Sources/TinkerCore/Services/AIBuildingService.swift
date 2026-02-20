import Foundation
#if canImport(FoundationModels)
import FoundationModels

@Generable(description: "A component in a user-built page layout")
public struct GeneratedComponent: Sendable {
    @Guide(description: "Component type: text, heading, counter, timer, stopwatch, checklist, habitTracker, progressBar, list, toggle, rating, slider, numberDisplay, dateDisplay, divider, spacer, quote, calendar, image, button")
    public var type: String

    @Guide(description: "Display label for the component")
    public var label: String
}

@Generable(description: "A page layout containing multiple components arranged vertically")
public struct GeneratedLayout: Sendable {
    @Guide(description: "Title for the page")
    public var title: String

    @Guide(description: "Array of components to place on the page, ordered top to bottom")
    public var components: [GeneratedComponent]
}

public struct AIBuildingService: Sendable {
    public init() {}

    public func generateLayout(from prompt: String) async throws -> GeneratedLayout {
        let session = LanguageModelSession {
            """
            You are a layout builder for a personal tools app called Tinker. \
            Users describe what they want to build and you create a page layout \
            with appropriate components. Available component types: text, heading, \
            counter, timer, stopwatch, checklist, habitTracker, progressBar, list, \
            toggle, rating, slider, numberDisplay, dateDisplay, divider, spacer, \
            quote, calendar, image, button. Choose components that best match the \
            user's request. Use heading for section titles and dividers between sections. \
            Keep layouts practical with 5-15 components.
            """
        }

        let response = try await session.respond(
            to: prompt,
            generating: GeneratedLayout.self
        )
        return response.content
    }

    public func applyLayout(_ layout: GeneratedLayout, to page: Page) -> [Component] {
        var components: [Component] = []
        for (index, generated) in layout.components.enumerated() {
            let type = ComponentType(rawValue: generated.type) ?? .text
            let component = Component(
                type: type,
                sortOrder: index,
                label: generated.label
            )
            component.page = page
            components.append(component)
        }
        return components
    }
}
#else
public struct GeneratedComponent: Sendable {
    public var type: String
    public var label: String
}

public struct GeneratedLayout: Sendable {
    public var title: String
    public var components: [GeneratedComponent]
}

public struct AIBuildingService: Sendable {
    public init() {}

    public func generateLayout(from prompt: String) async throws -> GeneratedLayout {
        throw AIBuildError.unavailable
    }

    public func applyLayout(_ layout: GeneratedLayout, to page: Page) -> [Component] {
        var components: [Component] = []
        for (index, generated) in layout.components.enumerated() {
            let type = ComponentType(rawValue: generated.type) ?? .text
            let component = Component(
                type: type,
                sortOrder: index,
                label: generated.label
            )
            component.page = page
            components.append(component)
        }
        return components
    }
}

public enum AIBuildError: Error {
    case unavailable
}
#endif
