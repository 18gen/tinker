#if canImport(UIKit)
import UIKit

public struct HapticService: Sendable {
    public init() {}

    public func lightTap() {
        let generator = UIImpactFeedbackGenerator(style: .light)
        generator.impactOccurred()
    }

    public func mediumTap() {
        let generator = UIImpactFeedbackGenerator(style: .medium)
        generator.impactOccurred()
    }

    public func heavyTap() {
        let generator = UIImpactFeedbackGenerator(style: .heavy)
        generator.impactOccurred()
    }

    public func success() {
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(.success)
    }

    public func warning() {
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(.warning)
    }

    public func selectionChanged() {
        let generator = UISelectionFeedbackGenerator()
        generator.selectionChanged()
    }
}
#else
public struct HapticService: Sendable {
    public init() {}
    public func lightTap() {}
    public func mediumTap() {}
    public func heavyTap() {}
    public func success() {}
    public func warning() {}
    public func selectionChanged() {}
}
#endif
