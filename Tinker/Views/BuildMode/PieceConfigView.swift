import SwiftUI
import SwiftData
import TinkerCore

struct PieceConfigView: View {
    @Bindable var component: Component
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext

    var body: some View {
        NavigationStack {
            Form {
                Section("General") {
                    TextField("Label", text: Binding(
                        get: { component.label ?? "" },
                        set: { component.label = $0.isEmpty ? nil : $0 }
                    ))
                }

                typeSpecificSection
            }
            .navigationTitle(component.type.displayName)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") {
                        try? modelContext.save()
                        dismiss()
                    }
                }
            }
        }
    }

    @ViewBuilder
    private var typeSpecificSection: some View {
        switch component.type {
        case .text, .heading:
            Section("Content") {
                TextField("Text", text: propertyBinding("text", default: ""))
                if component.type == .heading {
                    Picker("Level", selection: propertyIntBinding("level", default: 1)) {
                        Text("H1").tag(1)
                        Text("H2").tag(2)
                        Text("H3").tag(3)
                    }
                }
            }
        case .counter:
            Section("Settings") {
                TextField("Label", text: propertyBinding("label", default: "Counter"))
            }
        case .timer:
            Section("Settings") {
                Picker("Duration", selection: propertyIntBinding("duration", default: 300)) {
                    Text("1 min").tag(60)
                    Text("5 min").tag(300)
                    Text("10 min").tag(600)
                    Text("15 min").tag(900)
                    Text("25 min").tag(1500)
                    Text("30 min").tag(1800)
                }
            }
        case .quote:
            Section("Content") {
                TextField("Quote", text: propertyBinding("text", default: ""))
                TextField("Author", text: propertyBinding("author", default: ""))
            }
        case .progressBar:
            Section("Settings") {
                TextField("Goal", text: propertyBinding("goal", default: "100"))
                    .keyboardType(.numberPad)
            }
        case .slider:
            Section("Range") {
                TextField("Min", text: propertyBinding("min", default: "0"))
                    .keyboardType(.numberPad)
                TextField("Max", text: propertyBinding("max", default: "100"))
                    .keyboardType(.numberPad)
            }
        case .rating:
            Section("Settings") {
                Picker("Max Stars", selection: propertyIntBinding("maxRating", default: 5)) {
                    Text("3").tag(3)
                    Text("5").tag(5)
                    Text("10").tag(10)
                }
            }
        case .numberDisplay:
            Section("Format") {
                TextField("Prefix", text: propertyBinding("prefix", default: ""))
                TextField("Suffix", text: propertyBinding("suffix", default: ""))
            }
        case .spacer:
            Section("Settings") {
                Picker("Height", selection: propertyIntBinding("height", default: 20)) {
                    Text("Small (10)").tag(10)
                    Text("Medium (20)").tag(20)
                    Text("Large (40)").tag(40)
                }
            }
        default:
            EmptyView()
        }
    }

    private func propertyBinding(_ key: String, default defaultValue: String) -> Binding<String> {
        Binding(
            get: { component.getStringProperty(key) ?? defaultValue },
            set: { component.setProperty(key, value: $0) }
        )
    }

    private func propertyIntBinding(_ key: String, default defaultValue: Int) -> Binding<Int> {
        Binding(
            get: { component.getIntProperty(key) ?? defaultValue },
            set: { component.setProperty(key, value: $0) }
        )
    }
}
