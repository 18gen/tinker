import SwiftUI
import TinkerCore

struct TextPieceView: View {
    let component: Component

    private var text: String {
        component.getStringProperty("text") ?? "Tap to edit"
    }

    private var alignment: TextAlignment {
        switch component.getStringProperty("alignment") {
        case "center": .center
        case "trailing": .trailing
        default: .leading
        }
    }

    @Environment(\.theme) private var theme

    var body: some View {
        Text(text)
            .font(theme.bodyFont)
            .foregroundStyle(theme.textColor)
            .multilineTextAlignment(alignment)
            .frame(maxWidth: .infinity, alignment: alignment.frameAlignment)
            .padding(8)
    }
}

private extension TextAlignment {
    var frameAlignment: Alignment {
        switch self {
        case .center: .center
        case .trailing: .trailing
        default: .leading
        }
    }
}
