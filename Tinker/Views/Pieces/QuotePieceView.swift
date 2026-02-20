import SwiftUI
import TinkerCore

struct QuotePieceView: View {
    let component: Component
    @Environment(\.theme) private var theme

    private var text: String {
        component.getStringProperty("text") ?? "The best way to predict the future is to create it."
    }

    private var author: String? {
        component.getStringProperty("author")
    }

    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            Rectangle()
                .fill(theme.accentColor)
                .frame(width: 3)
            VStack(alignment: .leading, spacing: 4) {
                Text(text)
                    .font(theme.bodyFont.italic())
                    .foregroundStyle(theme.textColor)
                if let author {
                    Text("— \(author)")
                        .font(theme.captionFont)
                        .foregroundStyle(theme.textSecondaryColor)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(8)
    }
}
