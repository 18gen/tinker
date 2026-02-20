import SwiftUI
import TinkerCore

struct SpacerPieceView: View {
    let component: Component

    private var height: Double {
        component.getDoubleProperty("height") ?? 20
    }

    var body: some View {
        Color.clear
            .frame(height: height)
    }
}
