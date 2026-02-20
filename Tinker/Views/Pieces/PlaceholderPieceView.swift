import SwiftUI
import TinkerCore

struct PlaceholderPieceView: View {
    let component: Component

    var body: some View {
        VStack(spacing: 6) {
            Image(systemName: component.type.iconName)
                .font(.title2)
                .foregroundStyle(.secondary)
            Text(component.type.displayName)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, minHeight: 60)
        .background(.fill.tertiary, in: .rect(cornerRadius: 8))
    }
}
