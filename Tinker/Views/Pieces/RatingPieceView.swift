import SwiftUI
import TinkerCore

struct RatingPieceView: View {
    let component: Component
    let dataStore: ComponentDataStore
    @Environment(\.theme) private var theme

    private var rating: Int {
        dataStore.getInt(componentId: component.id, key: "rating") ?? 0
    }

    private var maxRating: Int {
        component.getIntProperty("maxRating") ?? 5
    }

    private var label: String {
        component.label ?? component.getStringProperty("label") ?? "Rating"
    }

    var body: some View {
        VStack(spacing: 6) {
            Text(label)
                .font(theme.captionFont)
                .foregroundStyle(theme.textSecondaryColor)
            HStack(spacing: 4) {
                ForEach(1...maxRating, id: \.self) { star in
                    Image(systemName: star <= rating ? "star.fill" : "star")
                        .font(.system(.title3, design: theme.fontDesign))
                        .foregroundStyle(star <= rating ? .yellow : theme.textSecondaryColor)
                        .onTapGesture {
                            let newValue = star == rating ? 0 : star
                            dataStore.setInt(componentId: component.id, key: "rating", value: newValue)
                        }
                }
            }
        }
        .frame(maxWidth: .infinity, minHeight: 60)
        .padding(8)
    }
}
