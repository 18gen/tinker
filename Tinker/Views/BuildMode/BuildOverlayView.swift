import SwiftUI
import SwiftData
import TinkerCore

struct BuildOverlayView: View {
    let component: Component
    let page: Page
    @Bindable var pageState: PageState
    @Environment(\.modelContext) private var modelContext

    private var isSelected: Bool {
        pageState.selectedComponent?.id == component.id
    }

    var body: some View {
        ZStack(alignment: .topTrailing) {
            // Selection border only — no fill, so content shows through
            RoundedRectangle(cornerRadius: 8)
                .stroke(isSelected ? Color.blue : Color.secondary.opacity(0.3), lineWidth: isSelected ? 2 : 1)

            if isSelected {
                // Floating toolbar above the component
                HStack(spacing: 6) {
                    Button {
                        pageState.showPieceConfig = true
                    } label: {
                        Image(systemName: "gearshape")
                            .font(.caption)
                            .padding(6)
                            .background(.ultraThinMaterial, in: .circle)
                    }

                    Button {
                        duplicateComponent()
                    } label: {
                        Image(systemName: "doc.on.doc")
                            .font(.caption)
                            .padding(6)
                            .background(.ultraThinMaterial, in: .circle)
                    }

                    Button(role: .destructive) {
                        deleteComponent()
                    } label: {
                        Image(systemName: "trash")
                            .font(.caption)
                            .padding(6)
                            .background(.ultraThinMaterial, in: .circle)
                    }
                }
                .padding(4)
                .transition(.scale.combined(with: .opacity))
            }
        }
        .contentShape(Rectangle())
        .onTapGesture {
            if isSelected {
                pageState.deselectComponent()
            } else {
                pageState.selectComponent(component)
            }
        }
    }

    private func duplicateComponent() {
        let copy = Component(
            type: component.type,
            sortOrder: (component.page?.nextSortOrder ?? 0),
            label: component.label
        )
        copy.properties = component.properties
        copy.styleData = component.styleData
        copy.page = component.page
        modelContext.insert(copy)
        try? modelContext.save()
    }

    private func deleteComponent() {
        pageState.deselectComponent()
        modelContext.delete(component)
        try? modelContext.save()
    }
}
