import SwiftUI
import TinkerCore

struct DateDisplayPieceView: View {
    let component: Component
    @Environment(\.theme) private var theme

    private var format: String {
        component.getStringProperty("format") ?? "full"
    }

    var body: some View {
        VStack(spacing: 4) {
            Text(Date(), style: dateStyle)
                .font(.system(.title3, design: theme.fontDesign).bold())
                .foregroundStyle(theme.textColor)
            if format == "full" {
                Text(Date(), style: .time)
                    .font(theme.captionFont)
                    .foregroundStyle(theme.textSecondaryColor)
            }
        }
        .frame(maxWidth: .infinity, minHeight: 60)
        .padding(8)
    }

    private var dateStyle: Text.DateStyle {
        switch format {
        case "date": .date
        case "time": .time
        case "relative": .relative
        default: .date
        }
    }
}
