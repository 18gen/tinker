import AppIntents

public struct TinkerShortcuts: AppShortcutsProvider {
    public static var appShortcuts: [AppShortcut] {
        AppShortcut(
            intent: IncrementCounterIntent(),
            phrases: [
                "Increment my counter in \(.applicationName)",
                "Add one to counter in \(.applicationName)"
            ],
            shortTitle: "Increment Counter",
            systemImageName: "plus.circle"
        )
        AppShortcut(
            intent: DecrementCounterIntent(),
            phrases: [
                "Decrement my counter in \(.applicationName)",
                "Subtract one from counter in \(.applicationName)"
            ],
            shortTitle: "Decrement Counter",
            systemImageName: "minus.circle"
        )
        AppShortcut(
            intent: ToggleComponentIntent(),
            phrases: [
                "Toggle in \(.applicationName)",
                "Flip toggle in \(.applicationName)"
            ],
            shortTitle: "Toggle",
            systemImageName: "switch.2"
        )
        AppShortcut(
            intent: CompleteHabitIntent(),
            phrases: [
                "Complete habit in \(.applicationName)",
                "Mark habit done in \(.applicationName)"
            ],
            shortTitle: "Complete Habit",
            systemImageName: "checkmark.circle"
        )
    }
}
