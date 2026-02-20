import Foundation

public struct TemplateService: Sendable {
    public init() {}

    public func applyTemplate(_ template: StarterTemplate, to page: Page) -> [Component] {
        page.title = template.name

        // Map rowGroup indices to UUID strings for grouping
        var groupMap: [Int: String] = [:]
        for tc in template.components {
            if let rg = tc.rowGroup, groupMap[rg] == nil {
                groupMap[rg] = UUID().uuidString
            }
        }

        var components: [Component] = []
        for (index, tc) in template.components.enumerated() {
            let component = Component(
                type: tc.type,
                sortOrder: index,
                label: tc.label,
                rowGroupId: tc.rowGroup.flatMap { groupMap[$0] },
                widthWeight: 1.0
            )
            component.page = page

            if !tc.properties.isEmpty {
                let anyDict = tc.properties.mapValues { value -> Any in
                    switch value {
                    case .string(let v): return v
                    case .int(let v): return v
                    case .double(let v): return v
                    case .bool(let v): return v
                    }
                }
                component.setProperties(anyDict)
            }

            components.append(component)
        }
        return components
    }
}
