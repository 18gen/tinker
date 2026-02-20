import Foundation

public struct Palette: Sendable, Identifiable {
    public var id: String
    public var name: String
    public var background: String
    public var surface: String
    public var primary: String
    public var secondary: String
    public var accent: String
    public var text: String
    public var textSecondary: String

    public init(
        id: String, name: String,
        background: String, surface: String,
        primary: String, secondary: String, accent: String,
        text: String, textSecondary: String
    ) {
        self.id = id
        self.name = name
        self.background = background
        self.surface = surface
        self.primary = primary
        self.secondary = secondary
        self.accent = accent
        self.text = text
        self.textSecondary = textSecondary
    }
}

public enum PaletteLibrary {
    public static let all: [Palette] = [
        paper, midnight, matcha, sunset, blueprint,
        terracotta, lavender, neon, ink, cottonCandy
    ]

    public static func palette(for id: String) -> Palette {
        all.first { $0.id == id } ?? paper
    }

    public static let paper = Palette(
        id: "paper", name: "Paper",
        background: "#FAFAF8", surface: "#FFFFFF",
        primary: "#1A1A1A", secondary: "#6B6B6B", accent: "#3B82F6",
        text: "#1A1A1A", textSecondary: "#9CA3AF"
    )

    public static let midnight = Palette(
        id: "midnight", name: "Midnight",
        background: "#0F172A", surface: "#1E293B",
        primary: "#F8FAFC", secondary: "#94A3B8", accent: "#818CF8",
        text: "#F8FAFC", textSecondary: "#64748B"
    )

    public static let matcha = Palette(
        id: "matcha", name: "Matcha",
        background: "#F0F4E8", surface: "#F8FAF2",
        primary: "#2D3B1E", secondary: "#6B7F52", accent: "#84A94E",
        text: "#2D3B1E", textSecondary: "#8B9B78"
    )

    public static let sunset = Palette(
        id: "sunset", name: "Sunset",
        background: "#FFF7ED", surface: "#FFFBF5",
        primary: "#431407", secondary: "#9A3412", accent: "#F97316",
        text: "#431407", textSecondary: "#C2410C"
    )

    public static let blueprint = Palette(
        id: "blueprint", name: "Blueprint",
        background: "#EFF6FF", surface: "#F8FBFF",
        primary: "#1E3A5F", secondary: "#3B6AA0", accent: "#2563EB",
        text: "#1E3A5F", textSecondary: "#6B8BBD"
    )

    public static let terracotta = Palette(
        id: "terracotta", name: "Terracotta",
        background: "#FDF2EC", surface: "#FFF8F4",
        primary: "#4A2C1A", secondary: "#8B5E3C", accent: "#C2703E",
        text: "#4A2C1A", textSecondary: "#A67C5B"
    )

    public static let lavender = Palette(
        id: "lavender", name: "Lavender",
        background: "#F5F3FF", surface: "#FAFAFF",
        primary: "#2E1065", secondary: "#6D28D9", accent: "#8B5CF6",
        text: "#2E1065", textSecondary: "#A78BFA"
    )

    public static let neon = Palette(
        id: "neon", name: "Neon",
        background: "#0A0A0A", surface: "#171717",
        primary: "#FAFAFA", secondary: "#A3A3A3", accent: "#22D3EE",
        text: "#FAFAFA", textSecondary: "#737373"
    )

    public static let ink = Palette(
        id: "ink", name: "Ink",
        background: "#1C1917", surface: "#292524",
        primary: "#FAFAF9", secondary: "#A8A29E", accent: "#F59E0B",
        text: "#FAFAF9", textSecondary: "#78716C"
    )

    public static let cottonCandy = Palette(
        id: "cotton_candy", name: "Cotton Candy",
        background: "#FDF2F8", surface: "#FFF5FA",
        primary: "#4A1942", secondary: "#9D4EDD", accent: "#EC4899",
        text: "#4A1942", textSecondary: "#C084FC"
    )
}
