import SwiftUI
import SwiftData
import TinkerCore

@Observable
final class PageState {
    var isEditing = false
    var selectedComponent: Component?
    var showPiecePalette = false
    var showPieceConfig = false
    var draggedComponent: Component?

    private let haptics = HapticService()

    func enterBuildMode() {
        haptics.heavyTap()
        withAnimation(.spring(duration: 0.4)) {
            isEditing = true
        }
    }

    func exitBuildMode() {
        haptics.mediumTap()
        withAnimation(.spring(duration: 0.3)) {
            isEditing = false
            selectedComponent = nil
            showPiecePalette = false
            showPieceConfig = false
            draggedComponent = nil
        }
    }

    func selectComponent(_ component: Component) {
        haptics.selectionChanged()
        withAnimation(.easeInOut(duration: 0.2)) {
            selectedComponent = component
        }
    }

    func deselectComponent() {
        withAnimation(.easeInOut(duration: 0.2)) {
            selectedComponent = nil
            showPieceConfig = false
        }
    }

    // MARK: - Insert (move as standalone row)

    /// Moves a component to before/after a target, removing it from any existing group.
    func insertComponent(
        id sourceId: UUID,
        relativeTo targetId: UUID,
        position: DropPosition,
        in page: Page,
        modelContext: ModelContext
    ) {
        let sorted = page.sortedComponents
        guard let source = sorted.first(where: { $0.id == sourceId }),
              let targetIndex = sorted.firstIndex(where: { $0.id == targetId }),
              sourceId != targetId else { return }

        haptics.success()

        // Ungroup the source component
        ungroupIfNeeded(source, in: page)

        // Calculate insertion index
        let insertIndex = position == .below ? targetIndex + 1 : targetIndex

        // Rebuild sort order
        var ids = sorted.map(\.id)
        if let sourceIndex = ids.firstIndex(of: sourceId) {
            ids.remove(at: sourceIndex)
        }
        let clampedIndex = min(insertIndex, ids.count)
        ids.insert(sourceId, at: max(0, clampedIndex))

        withAnimation(.spring(duration: 0.3)) {
            for (newOrder, id) in ids.enumerated() {
                if let comp = sorted.first(where: { $0.id == id }) {
                    comp.sortOrder = newOrder
                }
            }
        }
        try? modelContext.save()
    }

    // MARK: - Group (side-by-side)

    /// Groups a component side-by-side with a target component.
    func groupComponent(
        id sourceId: UUID,
        with targetId: UUID,
        position: DropPosition,
        in page: Page,
        modelContext: ModelContext
    ) {
        let sorted = page.sortedComponents
        guard let source = sorted.first(where: { $0.id == sourceId }),
              let target = sorted.first(where: { $0.id == targetId }),
              sourceId != targetId else { return }

        // Check max group size (3)
        let targetGroupId = target.rowGroupId ?? UUID().uuidString
        let currentGroupCount = sorted.filter { $0.rowGroupId == targetGroupId }.count
        let effectiveCount = target.rowGroupId == nil ? 1 : currentGroupCount
        guard effectiveCount < 3 else {
            // Fall back to insert
            insertComponent(id: sourceId, relativeTo: targetId, position: .below, in: page, modelContext: modelContext)
            return
        }

        haptics.success()

        // Remove source from its old group
        ungroupIfNeeded(source, in: page)

        // Assign the group
        if target.rowGroupId == nil {
            target.rowGroupId = targetGroupId
        }
        source.rowGroupId = targetGroupId
        source.widthWeight = 1.0

        // Position source adjacent to target in sortOrder
        var ids = sorted.map(\.id)
        if let sourceIndex = ids.firstIndex(of: sourceId) {
            ids.remove(at: sourceIndex)
        }
        if let targetIndex = ids.firstIndex(of: targetId) {
            let insertAt = position == .left ? targetIndex : targetIndex + 1
            ids.insert(sourceId, at: min(insertAt, ids.count))
        }

        withAnimation(.spring(duration: 0.3)) {
            for (newOrder, id) in ids.enumerated() {
                if let comp = sorted.first(where: { $0.id == id }) {
                    comp.sortOrder = newOrder
                }
            }
        }
        try? modelContext.save()
    }

    // MARK: - Ungroup

    /// Removes a component from its group. If only 1 remains, clears that one's groupId too.
    private func ungroupIfNeeded(_ component: Component, in page: Page) {
        guard let groupId = component.rowGroupId else { return }
        component.rowGroupId = nil

        // Check remaining members
        let remaining = page.components.filter { $0.rowGroupId == groupId }
        if remaining.count == 1 {
            remaining.first?.rowGroupId = nil
        }
    }

    // MARK: - Legacy (kept for compatibility)

    func moveComponent(id sourceId: UUID, toPositionOf destId: UUID, in page: Page, modelContext: ModelContext) {
        insertComponent(id: sourceId, relativeTo: destId, position: .above, in: page, modelContext: modelContext)
    }
}
