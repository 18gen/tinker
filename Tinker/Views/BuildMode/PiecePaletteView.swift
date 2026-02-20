import SwiftUI
import TinkerCore

struct PiecePaletteView: View {
    let onSelect: (ComponentType) -> Void
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            List {
                ForEach(PieceCategory.allCases, id: \.rawValue) { category in
                    Section {
                        let types = ComponentType.allCases.filter { $0.category == category }
                        ForEach(types, id: \.rawValue) { type in
                            Button {
                                onSelect(type)
                                dismiss()
                            } label: {
                                Label {
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(type.displayName)
                                            .font(.body)
                                        Text(typeDescription(type))
                                            .font(.caption)
                                            .foregroundStyle(.secondary)
                                    }
                                } icon: {
                                    Image(systemName: type.iconName)
                                        .frame(width: 28)
                                }
                            }
                            .tint(.primary)
                        }
                    } header: {
                        Label(category.displayName, systemImage: category.iconName)
                    }
                }
            }
            .navigationTitle("Add Piece")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
        }
    }

    private func typeDescription(_ type: ComponentType) -> String {
        switch type {
        case .text: "Display text content"
        case .heading: "Section heading"
        case .counter: "Tap to count up or down"
        case .timer: "Countdown timer"
        case .stopwatch: "Elapsed time tracker"
        case .checklist: "Check off items"
        case .habitTracker: "Daily habit with streak"
        case .progressBar: "Track progress to a goal"
        case .list: "Ordered list of items"
        case .toggle: "On/off switch"
        case .rating: "Star rating"
        case .slider: "Adjustable value"
        case .numberDisplay: "Show a number"
        case .dateDisplay: "Current date and time"
        case .divider: "Visual separator"
        case .spacer: "Empty space"
        case .quote: "Styled quote block"
        case .calendar: "Monthly calendar view"
        case .image: "Photo from library"
        case .button: "Action button with bindings"
        }
    }
}
