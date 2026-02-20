import SwiftUI
import SwiftData
import FoundationModels
import TinkerCore

struct AIBuildView: View {
    let page: Page
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @State private var prompt = ""
    @State private var isGenerating = false
    @State private var generatedLayout: GeneratedLayout?
    @State private var error: String?

    private let service = AIBuildingService()
    private let model = SystemLanguageModel.default

    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                // Prompt input
                VStack(alignment: .leading, spacing: 8) {
                    Text("What do you want to build?")
                        .font(.headline)
                    TextField(
                        "e.g., a habit tracker for reading, a workout log, a daily planner...",
                        text: $prompt,
                        axis: .vertical
                    )
                    .lineLimit(3...6)
                    .textFieldStyle(.roundedBorder)
                }

                // Suggestions
                if prompt.isEmpty && generatedLayout == nil {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Try something like:")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        ForEach(suggestions, id: \.self) { suggestion in
                            Button {
                                prompt = suggestion
                            } label: {
                                Text(suggestion)
                                    .font(.subheadline)
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 6)
                                    .background(.fill.tertiary, in: .capsule)
                            }
                            .tint(.primary)
                        }
                    }
                }

                // Generate button
                Button {
                    generate()
                } label: {
                    if isGenerating {
                        ProgressView()
                            .frame(maxWidth: .infinity)
                    } else {
                        Label("Build with AI", systemImage: "sparkles")
                            .frame(maxWidth: .infinity)
                    }
                }
                .buttonStyle(.borderedProminent)
                .disabled(prompt.isEmpty || isGenerating)

                // Preview
                if let layout = generatedLayout {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Preview: \(layout.title)")
                            .font(.headline)
                        ScrollView {
                            VStack(alignment: .leading, spacing: 4) {
                                ForEach(Array(layout.components.enumerated()), id: \.offset) { _, comp in
                                    HStack {
                                        Image(systemName: (ComponentType(rawValue: comp.type) ?? .text).iconName)
                                            .frame(width: 20)
                                            .foregroundStyle(.secondary)
                                        Text(comp.label)
                                            .font(.subheadline)
                                        Spacer()
                                    }
                                    .padding(.vertical, 2)
                                }
                            }
                        }
                        .frame(maxHeight: 200)

                        Button {
                            applyLayout(layout)
                        } label: {
                            Label("Apply to Page", systemImage: "checkmark")
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.borderedProminent)
                        .tint(.green)
                    }
                }

                if let error {
                    Text(error)
                        .font(.caption)
                        .foregroundStyle(.red)
                }

                Spacer()
            }
            .padding()
            .navigationTitle("AI Build")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
        }
    }

    private var suggestions: [String] {
        [
            "A daily habit tracker with morning routine",
            "A reading log with ratings and notes",
            "A simple workout counter",
            "A project dashboard with progress",
            "A daily gratitude journal"
        ]
    }

    private func generate() {
        isGenerating = true
        error = nil
        Task {
            do {
                generatedLayout = try await service.generateLayout(from: prompt)
            } catch {
                self.error = "Generation failed. Please try again."
            }
            isGenerating = false
        }
    }

    private func applyLayout(_ layout: GeneratedLayout) {
        page.title = layout.title
        let components = service.applyLayout(layout, to: page)
        for component in components {
            modelContext.insert(component)
        }
        try? modelContext.save()
        dismiss()
    }
}
