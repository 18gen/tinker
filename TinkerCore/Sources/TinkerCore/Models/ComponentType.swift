import Foundation

public enum PieceCategory: String, CaseIterable, Sendable {
    case display
    case input
    case time
    case tracking
    case data
    case layout

    public var displayName: String {
        switch self {
        case .display: "Display"
        case .input: "Input"
        case .time: "Time"
        case .tracking: "Tracking"
        case .data: "Data"
        case .layout: "Layout"
        }
    }

    public var iconName: String {
        switch self {
        case .display: "text.alignleft"
        case .input: "slider.horizontal.3"
        case .time: "clock"
        case .tracking: "checklist"
        case .data: "chart.bar"
        case .layout: "rectangle.split.3x3"
        }
    }
}

public enum ComponentType: String, Codable, CaseIterable, Sendable {
    case text
    case heading
    case counter
    case timer
    case stopwatch
    case checklist
    case habitTracker
    case progressBar
    case list
    case toggle
    case rating
    case slider
    case numberDisplay
    case dateDisplay
    case divider
    case spacer
    case quote
    case calendar
    case image
    case button

    public var displayName: String {
        switch self {
        case .text: "Text"
        case .heading: "Heading"
        case .counter: "Counter"
        case .timer: "Timer"
        case .stopwatch: "Stopwatch"
        case .checklist: "Checklist"
        case .habitTracker: "Habit Tracker"
        case .progressBar: "Progress"
        case .list: "List"
        case .toggle: "Toggle"
        case .rating: "Rating"
        case .slider: "Slider"
        case .numberDisplay: "Number"
        case .dateDisplay: "Date"
        case .divider: "Divider"
        case .spacer: "Spacer"
        case .quote: "Quote"
        case .calendar: "Calendar"
        case .image: "Image"
        case .button: "Button"
        }
    }

    public var iconName: String {
        switch self {
        case .text: "text.alignleft"
        case .heading: "textformat.size.larger"
        case .counter: "plus.forwardslash.minus"
        case .timer: "timer"
        case .stopwatch: "stopwatch"
        case .checklist: "checklist"
        case .habitTracker: "flame"
        case .progressBar: "chart.bar.fill"
        case .list: "list.bullet"
        case .toggle: "switch.2"
        case .rating: "star"
        case .slider: "slider.horizontal.3"
        case .numberDisplay: "number"
        case .dateDisplay: "calendar"
        case .divider: "minus"
        case .spacer: "arrow.up.and.down"
        case .quote: "quote.opening"
        case .calendar: "calendar.badge.clock"
        case .image: "photo"
        case .button: "button.horizontal"
        }
    }

    public var category: PieceCategory {
        switch self {
        case .text, .heading, .quote, .numberDisplay: .display
        case .counter, .toggle, .rating, .slider, .button: .input
        case .timer, .stopwatch, .dateDisplay: .time
        case .checklist, .list, .habitTracker, .progressBar: .tracking
        case .calendar: .data
        case .divider, .spacer, .image: .layout
        }
    }

    public var defaultColumnSpan: Int {
        switch self {
        case .divider, .heading, .quote, .checklist, .list, .calendar, .image: 4
        case .counter, .timer, .stopwatch, .progressBar, .habitTracker: 2
        case .text, .numberDisplay, .dateDisplay: 2
        case .toggle, .rating, .slider, .button: 2
        case .spacer: 4
        }
    }

    public var defaultRowSpan: Int {
        switch self {
        case .calendar: 3
        case .checklist, .list, .image: 2
        case .quote: 1
        default: 1
        }
    }
}
