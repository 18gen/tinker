import SwiftUI
import SwiftData
import TinkerCore

struct TemplatePickerView: View {
    let page: Page
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    private let service = TemplateService()

    var body: some View {
        NavigationStack {
            ScrollView {
                LazyVGrid(
                    columns: [GridItem(.flexible()), GridItem(.flexible())],
                    spacing: 12
                ) {
                    ForEach(StarterTemplateLibrary.all) { template in
                        Button {
                            applyTemplate(template)
                        } label: {
                            VStack(spacing: 8) {
                                Image(systemName: template.iconName)
                                    .font(.largeTitle)
                                    .foregroundStyle(.tint)
                                Text(template.name)
                                    .font(.subheadline.bold())
                                    .foregroundStyle(.primary)
                                Text(template.description)
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                                    .multilineTextAlignment(.center)
                            }
                            .frame(maxWidth: .infinity, minHeight: 120)
                            .padding()
                            .background(.fill.tertiary, in: .rect(cornerRadius: 12))
                        }
                    }
                }
                .padding()
            }
            .navigationTitle("Templates")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
        }
    }

    private func applyTemplate(_ template: StarterTemplate) {
        // Remove existing components
        for component in page.components {
            modelContext.delete(component)
        }

        let components = service.applyTemplate(template, to: page)
        for component in components {
            modelContext.insert(component)
        }
        try? modelContext.save()
        dismiss()
    }
}
