import SwiftUI
import TinkerCore

struct HeadingPieceView: View {
    let component: Component
    @Environment(\.theme) private var theme

    private var text: String {
        component.getStringProperty("text") ?? "Heading"
    }

    private var level: Int {
        component.getIntProperty("level") ?? 1
    }

    var body: some View {
        Text(text)
            .font(theme.headingFont(level: level))
            .foregroundStyle(theme.textColor)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(8)
    }
}
