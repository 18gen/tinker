import SwiftUI
import SwiftData
import TinkerCore

/// A draggable divider handle shown between grouped components in build mode.
/// Tap to pick preset ratios, or drag to continuously adjust.
struct RowDividerHandle: View {
    let leftComponent: Component
    let rightComponent: Component
    let row: [Component]
    @Environment(\.modelContext) private var modelContext
    @Environment(\.theme) private var theme
    @State private var showPresets = false
    @State private var dragOffset: CGFloat = 0

    var body: some View {
        ZStack {
            // Visible handle
            Capsule()
                .fill(theme.accentColor.opacity(0.6))
                .frame(width: 6, height: 40)
                .contentShape(Rectangle().inset(by: -10))
                .gesture(dragGesture)
                .onTapGesture {
                    showPresets = true
                }
                .popover(isPresented: $showPresets) {
                    presetsView
                }
        }
        .frame(width: 16)
    }

    // MARK: - Drag gesture

    private var dragGesture: some Gesture {
        DragGesture(minimumDistance: 5)
            .onChanged { value in
                dragOffset = value.translation.width
            }
            .onEnded { value in
                applyDragOffset(value.translation.width)
                dragOffset = 0
            }
    }

    private func applyDragOffset(_ offset: CGFloat) {
        // Convert pixel offset to weight adjustment
        // Positive offset → left gets bigger, right gets smaller
        let sensitivity: Double = 0.005
        let delta = Double(offset) * sensitivity

        let newLeftWeight = max(0.3, leftComponent.widthWeight + delta)
        let newRightWeight = max(0.3, rightComponent.widthWeight - delta)

        leftComponent.widthWeight = newLeftWeight
        rightComponent.widthWeight = newRightWeight
        try? modelContext.save()
    }

    // MARK: - Presets popover

    @ViewBuilder
    private var presetsView: some View {
        VStack(spacing: 8) {
            Text("Ratio")
                .font(.caption.bold())
                .foregroundStyle(.secondary)

            if row.count == 2 {
                presetButton("Equal", weights: [1, 1])
                presetButton("Left heavy", weights: [2.3, 1])
                presetButton("Right heavy", weights: [1, 2.3])
            } else if row.count == 3 {
                presetButton("Equal", weights: [1, 1, 1])
                presetButton("Center focus", weights: [1, 2, 1])
            }
        }
        .padding(12)
        .presentationCompactAdaptation(.popover)
    }

    @ViewBuilder
    private func presetButton(_ label: String, weights: [Double]) -> some View {
        Button {
            applyPreset(weights)
            showPresets = false
        } label: {
            HStack(spacing: 4) {
                // Visual ratio preview
                HStack(spacing: 2) {
                    ForEach(Array(weights.enumerated()), id: \.offset) { _, w in
                        RoundedRectangle(cornerRadius: 2)
                            .fill(theme.accentColor.opacity(0.4))
                            .frame(width: CGFloat(w) * 20, height: 12)
                    }
                }

                Text(label)
                    .font(.caption)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.vertical, 4)
            .padding(.horizontal, 8)
            .background(isCurrentPreset(weights) ? theme.accentColor.opacity(0.15) : .clear, in: RoundedRectangle(cornerRadius: 6))
        }
        .buttonStyle(.plain)
    }

    private func isCurrentPreset(_ weights: [Double]) -> Bool {
        guard weights.count == row.count else { return false }
        let totalCurrent = row.map(\.widthWeight).reduce(0, +)
        let totalPreset = weights.reduce(0, +)
        for (i, comp) in row.enumerated() {
            let normalizedCurrent = comp.widthWeight / totalCurrent
            let normalizedPreset = weights[i] / totalPreset
            if abs(normalizedCurrent - normalizedPreset) > 0.05 { return false }
        }
        return true
    }

    private func applyPreset(_ weights: [Double]) {
        for (i, comp) in row.enumerated() {
            if i < weights.count {
                comp.widthWeight = weights[i]
            }
        }
        try? modelContext.save()
    }
}
