import SwiftUI
import TinkerCore

struct TimerPieceView: View {
    let component: Component
    let dataStore: ComponentDataStore
    @Environment(\.theme) private var theme
    @State private var isRunning = false
    @State private var endDate: Date?

    private var label: String {
        component.label ?? component.getStringProperty("label") ?? "Timer"
    }

    private var duration: TimeInterval {
        Double(component.getIntProperty("duration") ?? 300)
    }

    var body: some View {
        VStack(spacing: 8) {
            Text(label)
                .font(theme.captionFont)
                .foregroundStyle(theme.textSecondaryColor)

            if let endDate, isRunning {
                TimelineView(.periodic(from: .now, by: 1)) { context in
                    let remaining = max(0, endDate.timeIntervalSince(context.date))
                    Text(formatTime(remaining))
                        .font(.system(.title, design: theme.fontDesign).monospacedDigit().bold())
                        .foregroundStyle(theme.textColor)
                        .onChange(of: remaining <= 0) {
                            if remaining <= 0 {
                                isRunning = false
                                self.endDate = nil
                            }
                        }
                }
            } else {
                Text(formatTime(duration))
                    .font(.system(.title, design: theme.fontDesign).monospacedDigit().bold())
                    .foregroundStyle(theme.textColor)
            }

            Button {
                if isRunning {
                    isRunning = false
                    endDate = nil
                } else {
                    endDate = Date().addingTimeInterval(duration)
                    isRunning = true
                }
            } label: {
                Image(systemName: isRunning ? "stop.fill" : "play.fill")
                    .font(.system(.title3, design: theme.fontDesign))
            }
            .buttonStyle(.plain)
        }
        .frame(maxWidth: .infinity, minHeight: 80)
        .padding(8)
    }

    private func formatTime(_ interval: TimeInterval) -> String {
        let minutes = Int(interval) / 60
        let seconds = Int(interval) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
}
