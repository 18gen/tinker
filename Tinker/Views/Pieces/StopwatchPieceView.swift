import SwiftUI
import TinkerCore

struct StopwatchPieceView: View {
    let component: Component
    let dataStore: ComponentDataStore
    @Environment(\.theme) private var theme
    @State private var isRunning = false
    @State private var startDate: Date?
    @State private var accumulated: TimeInterval = 0

    private var label: String {
        component.label ?? component.getStringProperty("label") ?? "Stopwatch"
    }

    var body: some View {
        VStack(spacing: 8) {
            Text(label)
                .font(theme.captionFont)
                .foregroundStyle(theme.textSecondaryColor)

            if isRunning {
                TimelineView(.periodic(from: .now, by: 0.1)) { context in
                    let elapsed = accumulated + (startDate.map { context.date.timeIntervalSince($0) } ?? 0)
                    Text(formatTime(elapsed))
                        .font(.system(.title, design: theme.fontDesign).monospacedDigit().bold())
                        .foregroundStyle(theme.textColor)
                }
            } else {
                Text(formatTime(accumulated))
                    .font(.system(.title, design: theme.fontDesign).monospacedDigit().bold())
                    .foregroundStyle(theme.textColor)
            }

            HStack(spacing: 16) {
                Button {
                    if isRunning {
                        accumulated += startDate.map { Date().timeIntervalSince($0) } ?? 0
                        startDate = nil
                        isRunning = false
                    } else {
                        startDate = Date()
                        isRunning = true
                    }
                } label: {
                    Image(systemName: isRunning ? "pause.fill" : "play.fill")
                        .font(.system(.title3, design: theme.fontDesign))
                }
                Button {
                    isRunning = false
                    startDate = nil
                    accumulated = 0
                } label: {
                    Image(systemName: "arrow.counterclockwise")
                        .font(.system(.title3, design: theme.fontDesign))
                }
            }
            .buttonStyle(.plain)
        }
        .frame(maxWidth: .infinity, minHeight: 80)
        .padding(8)
    }

    private func formatTime(_ interval: TimeInterval) -> String {
        let minutes = Int(interval) / 60
        let seconds = Int(interval) % 60
        let tenths = Int(interval * 10) % 10
        return String(format: "%02d:%02d.%d", minutes, seconds, tenths)
    }
}
