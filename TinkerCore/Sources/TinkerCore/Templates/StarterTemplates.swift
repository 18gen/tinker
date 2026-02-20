import Foundation

public struct StarterTemplate: Sendable, Identifiable {
    public var id: String
    public var name: String
    public var description: String
    public var iconName: String
    public var components: [TemplateComponent]

    public init(id: String, name: String, description: String, iconName: String, components: [TemplateComponent]) {
        self.id = id
        self.name = name
        self.description = description
        self.iconName = iconName
        self.components = components
    }
}

public struct TemplateComponent: Sendable {
    public var type: ComponentType
    public var label: String?
    public var rowGroup: Int?  // Components with same rowGroup index are placed side-by-side
    public var properties: [String: AnyCodableValue]

    public init(type: ComponentType, label: String? = nil, rowGroup: Int? = nil, properties: [String: AnyCodableValue] = [:]) {
        self.type = type
        self.label = label
        self.rowGroup = rowGroup
        self.properties = properties
    }
}

public enum StarterTemplateLibrary {
    public static let all: [StarterTemplate] = [
        habitTracker, dailyPlanner, workoutLog, readingTracker,
        moodJournal, waterIntake, projectDashboard, mealPlanner,
        studyTimer, gratitudeJournal
    ]

    public static let habitTracker = StarterTemplate(
        id: "habit_tracker", name: "Habit Tracker", description: "Track daily habits with streaks",
        iconName: "flame",
        components: [
            TemplateComponent(type: .heading, label: "Daily Habits", properties: ["text": .string("Daily Habits")]),
            TemplateComponent(type: .habitTracker, label: "Exercise", rowGroup: 1),
            TemplateComponent(type: .habitTracker, label: "Reading", rowGroup: 1),
            TemplateComponent(type: .habitTracker, label: "Meditation", rowGroup: 2),
            TemplateComponent(type: .habitTracker, label: "Water", rowGroup: 2),
            TemplateComponent(type: .divider),
            TemplateComponent(type: .counter, label: "Days Active", rowGroup: 3),
            TemplateComponent(type: .progressBar, label: "Weekly Goal", rowGroup: 3, properties: ["goal": .int(7)]),
        ]
    )

    public static let dailyPlanner = StarterTemplate(
        id: "daily_planner", name: "Daily Planner", description: "Organize your day",
        iconName: "calendar",
        components: [
            TemplateComponent(type: .heading, label: "Today", properties: ["text": .string("Today")]),
            TemplateComponent(type: .dateDisplay),
            TemplateComponent(type: .quote),
            TemplateComponent(type: .divider),
            TemplateComponent(type: .checklist, label: "To Do"),
            TemplateComponent(type: .divider),
            TemplateComponent(type: .text, label: "Notes", properties: ["text": .string("Notes...")]),
        ]
    )

    public static let workoutLog = StarterTemplate(
        id: "workout_log", name: "Workout Log", description: "Track exercises and reps",
        iconName: "figure.run",
        components: [
            TemplateComponent(type: .heading, label: "Workout", properties: ["text": .string("Workout")]),
            TemplateComponent(type: .stopwatch, label: "Duration"),
            TemplateComponent(type: .counter, label: "Sets", rowGroup: 1),
            TemplateComponent(type: .counter, label: "Reps", rowGroup: 1),
            TemplateComponent(type: .counter, label: "Weight (kg)"),
            TemplateComponent(type: .divider),
            TemplateComponent(type: .checklist, label: "Exercises"),
            TemplateComponent(type: .rating, label: "How was it?"),
        ]
    )

    public static let readingTracker = StarterTemplate(
        id: "reading_tracker", name: "Reading Tracker", description: "Log books and pages",
        iconName: "book",
        components: [
            TemplateComponent(type: .heading, label: "Reading Log", properties: ["text": .string("Reading Log")]),
            TemplateComponent(type: .text, label: "Current Book", properties: ["text": .string("Enter book title...")]),
            TemplateComponent(type: .counter, label: "Pages Read", rowGroup: 1),
            TemplateComponent(type: .progressBar, label: "Book Progress", rowGroup: 1, properties: ["goal": .int(300)]),
            TemplateComponent(type: .divider),
            TemplateComponent(type: .habitTracker, label: "Read Today", rowGroup: 2),
            TemplateComponent(type: .rating, label: "Rating", rowGroup: 2),
            TemplateComponent(type: .list, label: "Want to Read"),
        ]
    )

    public static let moodJournal = StarterTemplate(
        id: "mood_journal", name: "Mood Journal", description: "Track your daily mood",
        iconName: "face.smiling",
        components: [
            TemplateComponent(type: .heading, label: "Mood", properties: ["text": .string("How are you feeling?")]),
            TemplateComponent(type: .dateDisplay, rowGroup: 1),
            TemplateComponent(type: .rating, label: "Mood", rowGroup: 1, properties: ["maxRating": .int(5)]),
            TemplateComponent(type: .slider, label: "Energy Level", rowGroup: 2, properties: ["min": .int(0), "max": .int(10)]),
            TemplateComponent(type: .slider, label: "Stress Level", rowGroup: 2, properties: ["min": .int(0), "max": .int(10)]),
            TemplateComponent(type: .divider),
            TemplateComponent(type: .text, label: "Journal", properties: ["text": .string("What happened today...")]),
        ]
    )

    public static let waterIntake = StarterTemplate(
        id: "water_intake", name: "Water Intake", description: "Stay hydrated",
        iconName: "drop",
        components: [
            TemplateComponent(type: .heading, label: "Water", properties: ["text": .string("Water Intake")]),
            TemplateComponent(type: .counter, label: "Glasses", rowGroup: 1),
            TemplateComponent(type: .progressBar, label: "Daily Goal", rowGroup: 1, properties: ["goal": .int(8)]),
            TemplateComponent(type: .button, label: "+1 Glass", rowGroup: 2),
            TemplateComponent(type: .button, label: "Reset", rowGroup: 2),
        ]
    )

    public static let projectDashboard = StarterTemplate(
        id: "project_dashboard", name: "Project Dashboard", description: "Track project progress",
        iconName: "chart.bar",
        components: [
            TemplateComponent(type: .heading, label: "Project", properties: ["text": .string("Project Dashboard")]),
            TemplateComponent(type: .progressBar, label: "Overall Progress", properties: ["goal": .int(100)]),
            TemplateComponent(type: .numberDisplay, label: "Tasks Done", rowGroup: 1),
            TemplateComponent(type: .numberDisplay, label: "Remaining", rowGroup: 1),
            TemplateComponent(type: .divider),
            TemplateComponent(type: .checklist, label: "Current Sprint"),
            TemplateComponent(type: .text, label: "Notes", properties: ["text": .string("Project notes...")]),
        ]
    )

    public static let mealPlanner = StarterTemplate(
        id: "meal_planner", name: "Meal Planner", description: "Plan your meals",
        iconName: "fork.knife",
        components: [
            TemplateComponent(type: .heading, label: "Meals", properties: ["text": .string("Meal Planner")]),
            TemplateComponent(type: .text, label: "Breakfast", rowGroup: 1, properties: ["text": .string("Breakfast...")]),
            TemplateComponent(type: .text, label: "Lunch", rowGroup: 1, properties: ["text": .string("Lunch...")]),
            TemplateComponent(type: .text, label: "Dinner", rowGroup: 2, properties: ["text": .string("Dinner...")]),
            TemplateComponent(type: .text, label: "Snacks", rowGroup: 2, properties: ["text": .string("Snacks...")]),
            TemplateComponent(type: .divider),
            TemplateComponent(type: .checklist, label: "Shopping List"),
        ]
    )

    public static let studyTimer = StarterTemplate(
        id: "study_timer", name: "Study Timer", description: "Pomodoro-style study sessions",
        iconName: "brain",
        components: [
            TemplateComponent(type: .heading, label: "Study", properties: ["text": .string("Study Session")]),
            TemplateComponent(type: .timer, label: "Focus Time", rowGroup: 1, properties: ["duration": .int(1500)]),
            TemplateComponent(type: .counter, label: "Sessions", rowGroup: 1),
            TemplateComponent(type: .divider),
            TemplateComponent(type: .checklist, label: "Topics"),
            TemplateComponent(type: .text, label: "Notes", properties: ["text": .string("Study notes...")]),
        ]
    )

    public static let gratitudeJournal = StarterTemplate(
        id: "gratitude_journal", name: "Gratitude Journal", description: "Daily gratitude practice",
        iconName: "heart",
        components: [
            TemplateComponent(type: .heading, label: "Gratitude", properties: ["text": .string("I'm grateful for...")]),
            TemplateComponent(type: .dateDisplay, rowGroup: 1),
            TemplateComponent(type: .rating, label: "Today's Mood", rowGroup: 1),
            TemplateComponent(type: .divider),
            TemplateComponent(type: .list, label: "Grateful For"),
            TemplateComponent(type: .quote, properties: ["text": .string("Gratitude turns what we have into enough.")]),
        ]
    )
}
