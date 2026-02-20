import SwiftUI
import SwiftData
import TinkerCore

struct PageView: View {
    let page: Page
    @Bindable var pageState: PageState
    @Environment(\.modelContext) private var modelContext
    @State private var themeEnv = ThemeEnvironment()
    @State private var dropTarget: DropTarget?

    private var dataStore: ComponentDataStore {
        ComponentDataStore(modelContext: modelContext)
    }

    /// Groups sorted components into block rows.
    /// nil rowGroupId → own row (full width), same rowGroupId → same row (side-by-side)
    private var blockRows: [[Component]] {
        var rows: [[Component]] = []
        let sorted = page.sortedComponents
        var i = 0
        while i < sorted.count {
            let comp = sorted[i]
            if let groupId = comp.rowGroupId {
                var group = [comp]
                while i + group.count < sorted.count,
                      sorted[i + group.count].rowGroupId == groupId {
                    group.append(sorted[i + group.count])
                }
                rows.append(group)
                i += group.count
            } else {
                rows.append([comp])
                i += 1
            }
        }
        return rows
    }

    var body: some View {
        let spacing = themeEnv.density.spacing

        ScrollView {
            LazyVStack(spacing: spacing) {
                ForEach(Array(blockRows.enumerated()), id: \.offset) { _, row in
                    if row.count == 1 {
                        componentCell(row[0])
                    } else {
                        rowView(row, spacing: spacing)
                    }
                }
            }
            .padding(themeEnv.density.horizontalPadding)
            .animation(.spring(duration: 0.3), value: page.sortedComponents.map(\.sortOrder))
        }
        .background(themeEnv.backgroundColor.ignoresSafeArea())
        .toolbarBackground(themeEnv.backgroundColor, for: .navigationBar)
        .toolbarBackground(.visible, for: .navigationBar)
        .toolbarColorScheme(themeEnv.preferredColorScheme, for: .navigationBar)
        .tint(themeEnv.accentColor)
        .environment(\.theme, themeEnv)
        .onLongPressGesture(minimumDuration: 0.5) {
            if !pageState.isEditing {
                pageState.enterBuildMode()
            }
        }
        .sheet(isPresented: $pageState.showPieceConfig) {
            if let component = pageState.selectedComponent {
                PieceConfigView(component: component)
            }
        }
        .onChange(of: page.themeData, initial: true) {
            themeEnv.configuration = page.theme
        }
    }

    // MARK: - Multi-component row

    @ViewBuilder
    private func rowView(_ row: [Component], spacing: CGFloat) -> some View {
        if pageState.isEditing {
            // In build mode: show divider handles between grouped components
            WeightedHStack(weights: row.map(\.widthWeight), spacing: spacing) {
                ForEach(row, id: \.id) { component in
                    componentCell(component)
                }
            }
            .overlay {
                // Divider handles between items
                GeometryReader { geo in
                    let totalWeight = row.map(\.widthWeight).reduce(0, +)
                    let totalSpacing = spacing * CGFloat(max(0, row.count - 1))
                    let availableWidth = geo.size.width - totalSpacing
                    ForEach(0..<row.count - 1, id: \.self) { idx in
                        let xPos = dividerXPosition(
                            index: idx,
                            row: row,
                            totalWeight: totalWeight,
                            availableWidth: availableWidth,
                            spacing: spacing
                        )
                        RowDividerHandle(
                            leftComponent: row[idx],
                            rightComponent: row[idx + 1],
                            row: row
                        )
                        .position(x: xPos, y: geo.size.height / 2)
                    }
                }
            }
        } else {
            WeightedHStack(weights: row.map(\.widthWeight), spacing: spacing) {
                ForEach(row, id: \.id) { component in
                    componentCell(component)
                }
            }
        }
    }

    /// Calculates the x position of the divider between items at `index` and `index+1`.
    private func dividerXPosition(
        index: Int,
        row: [Component],
        totalWeight: Double,
        availableWidth: CGFloat,
        spacing: CGFloat
    ) -> CGFloat {
        var x: CGFloat = 0
        for i in 0...index {
            let weight = row[i].widthWeight
            x += availableWidth * (weight / totalWeight)
            if i < index {
                x += spacing
            }
        }
        // Position at the gap between items
        return x + spacing / 2
    }

    // MARK: - Component cell

    @ViewBuilder
    private func componentCell(_ component: Component) -> some View {
        let renderer = ComponentRenderer(
            component: component,
            dataStore: dataStore
        )

        if pageState.isEditing {
            renderer
                .overlay {
                    BuildOverlayView(
                        component: component,
                        page: page,
                        pageState: pageState
                    )
                }
                .overlay {
                    dropZoneOverlay(for: component)
                }
                .opacity(pageState.draggedComponent?.id == component.id ? 0.3 : 1.0)
                .scaleEffect(pageState.draggedComponent?.id == component.id ? 0.95 : 1.0)
                .draggable(component.id.uuidString) {
                    HStack(spacing: 6) {
                        Image(systemName: component.type.iconName)
                        Text(component.label ?? component.type.displayName)
                            .font(.caption)
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 8))
                    .onAppear {
                        pageState.draggedComponent = component
                    }
                }
        } else {
            renderer
        }
    }

    // MARK: - Drop zones

    /// Overlays four invisible drop zones on each component in build mode.
    /// Left/Right edges → group side-by-side. Top/Bottom halves → insert as separate row.
    @ViewBuilder
    private func dropZoneOverlay(for component: Component) -> some View {
        let groupCount = countGroupMembers(for: component)
        let allowSide = groupCount < 3

        ZStack {
            HStack(spacing: 0) {
                // Left merge zone
                if allowSide {
                    dropZone(component: component, position: .left)
                        .frame(width: 40)
                }

                // Center: top/bottom insert zones
                VStack(spacing: 0) {
                    dropZone(component: component, position: .above)
                    dropZone(component: component, position: .below)
                }

                // Right merge zone
                if allowSide {
                    dropZone(component: component, position: .right)
                        .frame(width: 40)
                }
            }

            // Visual indicators
            dropIndicators(for: component)
        }
    }

    @ViewBuilder
    private func dropZone(component: Component, position: DropPosition) -> some View {
        Color.clear
            .contentShape(Rectangle())
            .dropDestination(for: String.self) { items, _ in
                guard let sourceIdString = items.first,
                      let sourceId = UUID(uuidString: sourceIdString),
                      sourceId != component.id else { return false }

                handleDrop(sourceId: sourceId, targetComponent: component, position: position)
                pageState.draggedComponent = nil
                dropTarget = nil
                return true
            } isTargeted: { isTargeted in
                withAnimation(.easeInOut(duration: 0.1)) {
                    if isTargeted {
                        dropTarget = DropTarget(componentId: component.id, position: position)
                    } else if dropTarget?.componentId == component.id && dropTarget?.position == position {
                        dropTarget = nil
                    }
                }
            }
    }

    @ViewBuilder
    private func dropIndicators(for component: Component) -> some View {
        if let target = dropTarget, target.componentId == component.id {
            switch target.position {
            case .above:
                VStack {
                    RoundedRectangle(cornerRadius: 2)
                        .fill(themeEnv.accentColor)
                        .frame(height: 3)
                        .padding(.horizontal, 4)
                    Spacer()
                }
                .transition(.opacity)
            case .below:
                VStack {
                    Spacer()
                    RoundedRectangle(cornerRadius: 2)
                        .fill(themeEnv.accentColor)
                        .frame(height: 3)
                        .padding(.horizontal, 4)
                }
                .transition(.opacity)
            case .left:
                HStack {
                    RoundedRectangle(cornerRadius: 2)
                        .fill(themeEnv.accentColor)
                        .frame(width: 3)
                        .padding(.vertical, 4)
                    Spacer()
                }
                .transition(.opacity)
            case .right:
                HStack {
                    Spacer()
                    RoundedRectangle(cornerRadius: 2)
                        .fill(themeEnv.accentColor)
                        .frame(width: 3)
                        .padding(.vertical, 4)
                }
                .transition(.opacity)
            }
        }
    }

    // MARK: - Drop handling

    private func countGroupMembers(for component: Component) -> Int {
        guard let groupId = component.rowGroupId else { return 1 }
        return page.sortedComponents.filter { $0.rowGroupId == groupId }.count
    }

    private func handleDrop(sourceId: UUID, targetComponent: Component, position: DropPosition) {
        switch position {
        case .above, .below:
            pageState.insertComponent(
                id: sourceId,
                relativeTo: targetComponent.id,
                position: position,
                in: page,
                modelContext: modelContext
            )
        case .left, .right:
            pageState.groupComponent(
                id: sourceId,
                with: targetComponent.id,
                position: position,
                in: page,
                modelContext: modelContext
            )
        }
    }
}

// MARK: - Drop types

enum DropPosition: Equatable {
    case above
    case below
    case left
    case right
}

struct DropTarget: Equatable {
    let componentId: UUID
    let position: DropPosition
}
