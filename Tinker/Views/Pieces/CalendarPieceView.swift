import SwiftUI
import TinkerCore

struct CalendarPieceView: View {
    let component: Component
    let dataStore: ComponentDataStore
    @Environment(\.theme) private var theme
    @State private var displayedMonth = Date()

    private let calendar = Calendar.current
    private let daysOfWeek = ["S", "M", "T", "W", "T", "F", "S"]

    var body: some View {
        VStack(spacing: 8) {
            // Month header
            HStack {
                Button {
                    moveMonth(-1)
                } label: {
                    Image(systemName: "chevron.left")
                        .font(theme.captionFont)
                }
                Spacer()
                Text(monthYearString)
                    .font(.system(.subheadline, design: theme.fontDesign).bold())
                    .foregroundStyle(theme.textColor)
                Spacer()
                Button {
                    moveMonth(1)
                } label: {
                    Image(systemName: "chevron.right")
                        .font(theme.captionFont)
                }
            }
            .buttonStyle(.plain)

            // Day headers
            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 7), spacing: 4) {
                ForEach(daysOfWeek, id: \.self) { day in
                    Text(day)
                        .font(.caption2)
                        .foregroundStyle(theme.textSecondaryColor)
                }

                // Day cells
                ForEach(Array(daysInMonth.enumerated()), id: \.offset) { _, day in
                    if let day {
                        let key = dateKey(for: day)
                        let isMarked = dataStore.getBool(componentId: component.id, key: key)
                        Text("\(calendar.component(.day, from: day))")
                            .font(theme.captionFont)
                            .frame(maxWidth: .infinity, minHeight: 24)
                            .background(
                                isMarked ? theme.accentColor.opacity(0.3) : Color.clear,
                                in: .circle
                            )
                            .foregroundColor(isToday(day) ? theme.accentColor : theme.textColor)
                            .onTapGesture {
                                dataStore.setBool(componentId: component.id, key: key, value: !isMarked)
                            }
                    } else {
                        Text("")
                            .frame(maxWidth: .infinity, minHeight: 24)
                    }
                }
            }
        }
        .padding(8)
    }

    private var monthYearString: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM yyyy"
        return formatter.string(from: displayedMonth)
    }

    private var daysInMonth: [Date?] {
        let range = calendar.range(of: .day, in: .month, for: displayedMonth)!
        let firstDay = calendar.date(from: calendar.dateComponents([.year, .month], from: displayedMonth))!
        let weekday = calendar.component(.weekday, from: firstDay) - 1

        var days: [Date?] = Array(repeating: nil, count: weekday)
        for day in range {
            if let date = calendar.date(byAdding: .day, value: day - 1, to: firstDay) {
                days.append(date)
            }
        }
        return days
    }

    private func moveMonth(_ offset: Int) {
        if let newDate = calendar.date(byAdding: .month, value: offset, to: displayedMonth) {
            displayedMonth = newDate
        }
    }

    private func isToday(_ date: Date) -> Bool {
        calendar.isDateInToday(date)
    }

    private func dateKey(for date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        return "cal_\(formatter.string(from: date))"
    }
}
