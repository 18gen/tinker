import SwiftUI

/// A custom layout that distributes children horizontally based on weights.
/// Each child's width is proportional to its weight relative to the total.
struct WeightedHStack: Layout {
    let weights: [Double]
    let spacing: CGFloat

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let totalWeight = weights.reduce(0, +)
        guard totalWeight > 0, !subviews.isEmpty else {
            return .zero
        }

        let availableWidth = (proposal.width ?? 0)
        let totalSpacing = spacing * CGFloat(max(0, subviews.count - 1))
        let distributableWidth = max(0, availableWidth - totalSpacing)

        // Height is the max height of all children when given their proportional width
        var maxHeight: CGFloat = 0
        for (index, subview) in subviews.enumerated() {
            let weight = index < weights.count ? weights[index] : 1.0
            let childWidth = distributableWidth * (weight / totalWeight)
            let childSize = subview.sizeThatFits(
                ProposedViewSize(width: childWidth, height: proposal.height)
            )
            maxHeight = max(maxHeight, childSize.height)
        }

        return CGSize(width: availableWidth, height: maxHeight)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let totalWeight = weights.reduce(0, +)
        guard totalWeight > 0, !subviews.isEmpty else { return }

        let totalSpacing = spacing * CGFloat(max(0, subviews.count - 1))
        let distributableWidth = max(0, bounds.width - totalSpacing)

        var x = bounds.minX
        for (index, subview) in subviews.enumerated() {
            let weight = index < weights.count ? weights[index] : 1.0
            let childWidth = distributableWidth * (weight / totalWeight)

            subview.place(
                at: CGPoint(x: x, y: bounds.minY),
                proposal: ProposedViewSize(width: childWidth, height: bounds.height)
            )
            x += childWidth + spacing
        }
    }
}
