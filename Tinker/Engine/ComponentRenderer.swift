import SwiftUI
import TinkerCore

struct ComponentRenderer: View {
    let component: Component
    let dataStore: ComponentDataStore

    var body: some View {
        Group {
            switch component.type {
            case .text:
                TextPieceView(component: component)
            case .heading:
                HeadingPieceView(component: component)
            case .divider:
                DividerPieceView(component: component)
            case .counter:
                CounterPieceView(component: component, dataStore: dataStore)
            case .toggle:
                TogglePieceView(component: component, dataStore: dataStore)
            case .rating:
                RatingPieceView(component: component, dataStore: dataStore)
            case .checklist:
                ChecklistPieceView(component: component, dataStore: dataStore)
            case .spacer:
                SpacerPieceView(component: component)
            case .numberDisplay:
                NumberDisplayPieceView(component: component, dataStore: dataStore)
            case .slider:
                SliderPieceView(component: component, dataStore: dataStore)
            case .dateDisplay:
                DateDisplayPieceView(component: component)
            case .quote:
                QuotePieceView(component: component)
            case .progressBar:
                ProgressBarPieceView(component: component, dataStore: dataStore)
            case .timer:
                TimerPieceView(component: component, dataStore: dataStore)
            case .stopwatch:
                StopwatchPieceView(component: component, dataStore: dataStore)
            case .list:
                ListPieceView(component: component, dataStore: dataStore)
            case .image:
                ImagePieceView(component: component, dataStore: dataStore)
            case .habitTracker:
                HabitTrackerPieceView(component: component, dataStore: dataStore)
            case .calendar:
                CalendarPieceView(component: component, dataStore: dataStore)
            case .button:
                ButtonPieceView(component: component, dataStore: dataStore)
            }
        }
    }
}
