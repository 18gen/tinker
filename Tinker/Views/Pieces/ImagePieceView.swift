import SwiftUI
import PhotosUI
import TinkerCore

struct ImagePieceView: View {
    let component: Component
    let dataStore: ComponentDataStore
    @Environment(\.theme) private var theme
    @State private var selectedItem: PhotosPickerItem?
    @State private var image: Image?

    var body: some View {
        Group {
            if let image {
                image
                    .resizable()
                    .scaledToFill()
                    .frame(maxWidth: .infinity, minHeight: 120)
                    .clipped()
                    .clipShape(.rect(cornerRadius: 8))
            } else {
                PhotosPicker(selection: $selectedItem, matching: .images) {
                    VStack(spacing: 8) {
                        Image(systemName: "photo.badge.plus")
                            .font(.system(.title, design: theme.fontDesign))
                            .foregroundStyle(theme.textSecondaryColor)
                        Text("Add Photo")
                            .font(theme.captionFont)
                            .foregroundStyle(theme.textSecondaryColor)
                    }
                    .frame(maxWidth: .infinity, minHeight: 120)
                    .background(theme.surfaceColor, in: .rect(cornerRadius: 8))
                }
            }
        }
        .onChange(of: selectedItem) {
            Task {
                if let data = try? await selectedItem?.loadTransferable(type: Data.self) {
                    if let uiImage = UIImage(data: data) {
                        image = Image(uiImage: uiImage)
                        if let compressed = uiImage.jpegData(compressionQuality: 0.7) {
                            dataStore.setValue(
                                componentId: component.id,
                                key: "imageData",
                                value: compressed.base64EncodedString()
                            )
                        }
                    }
                }
            }
        }
        .task {
            loadSavedImage()
        }
        .padding(4)
    }

    private func loadSavedImage() {
        guard let base64 = dataStore.getValue(componentId: component.id, key: "imageData"),
              let data = Data(base64Encoded: base64),
              let uiImage = UIImage(data: data) else { return }
        image = Image(uiImage: uiImage)
    }
}
