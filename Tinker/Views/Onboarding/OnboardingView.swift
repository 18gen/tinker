import SwiftUI
import SwiftData
import TinkerCore

struct OnboardingView: View {
    @Environment(\.modelContext) private var modelContext
    @Binding var hasCompletedOnboarding: Bool
    @State private var currentStep = 0

    private let templateService = TemplateService()

    var body: some View {
        TabView(selection: $currentStep) {
            // Step 1: Welcome
            VStack(spacing: 24) {
                Spacer()
                Image(systemName: "wrench.and.screwdriver")
                    .font(.system(size: 80))
                    .foregroundStyle(.tint)
                Text("Welcome to Tinker")
                    .font(.largeTitle.bold())
                Text("Build the tools only you need.")
                    .font(.title3)
                    .foregroundStyle(.secondary)
                Spacer()
                Button {
                    withAnimation { currentStep = 1 }
                } label: {
                    Text("Get Started")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                }
                .buttonStyle(.borderedProminent)
                .padding(.horizontal, 40)
            }
            .padding()
            .tag(0)

            // Step 2: How it works
            VStack(spacing: 24) {
                Spacer()
                VStack(spacing: 20) {
                    OnboardingFeatureRow(
                        icon: "puzzlepiece",
                        title: "Pieces",
                        description: "Choose from 20 interactive building blocks"
                    )
                    OnboardingFeatureRow(
                        icon: "hand.tap",
                        title: "Build Mode",
                        description: "Long press to enter, drag to rearrange"
                    )
                    OnboardingFeatureRow(
                        icon: "paintpalette",
                        title: "Themes",
                        description: "Customize colors, fonts, and density"
                    )
                    OnboardingFeatureRow(
                        icon: "sparkles",
                        title: "AI Build",
                        description: "Describe what you want, AI builds it"
                    )
                }
                Spacer()
                Button {
                    withAnimation { currentStep = 2 }
                } label: {
                    Text("Choose a Template")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                }
                .buttonStyle(.borderedProminent)
                .padding(.horizontal, 40)
            }
            .padding()
            .tag(1)

            // Step 3: Template selection
            VStack(spacing: 16) {
                Text("Start with a Template")
                    .font(.title2.bold())
                Text("Or start blank and build your own")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)

                ScrollView {
                    LazyVGrid(
                        columns: [GridItem(.flexible()), GridItem(.flexible())],
                        spacing: 12
                    ) {
                        // Blank option
                        Button {
                            completeOnboarding(template: nil)
                        } label: {
                            VStack(spacing: 8) {
                                Image(systemName: "square.dashed")
                                    .font(.largeTitle)
                                    .foregroundStyle(.secondary)
                                Text("Blank Page")
                                    .font(.subheadline.bold())
                                    .foregroundStyle(.primary)
                            }
                            .frame(maxWidth: .infinity, minHeight: 100)
                            .padding()
                            .background(.fill.tertiary, in: .rect(cornerRadius: 12))
                        }

                        ForEach(StarterTemplateLibrary.all) { template in
                            Button {
                                completeOnboarding(template: template)
                            } label: {
                                VStack(spacing: 8) {
                                    Image(systemName: template.iconName)
                                        .font(.largeTitle)
                                        .foregroundStyle(.tint)
                                    Text(template.name)
                                        .font(.subheadline.bold())
                                        .foregroundStyle(.primary)
                                }
                                .frame(maxWidth: .infinity, minHeight: 100)
                                .padding()
                                .background(.fill.tertiary, in: .rect(cornerRadius: 12))
                            }
                        }
                    }
                    .padding(.horizontal)
                }
            }
            .padding(.top)
            .tag(2)
        }
        .tabViewStyle(.page(indexDisplayMode: .always))
    }

    private func completeOnboarding(template: StarterTemplate?) {
        // Get or create the default page
        var descriptor = FetchDescriptor<Page>()
        descriptor.sortBy = [SortDescriptor(\Page.sortOrder)]
        guard let page = (try? modelContext.fetch(descriptor))?.first else { return }

        if let template {
            let components = templateService.applyTemplate(template, to: page)
            for component in components {
                modelContext.insert(component)
            }
            try? modelContext.save()
        }

        withAnimation {
            hasCompletedOnboarding = true
        }
    }
}

struct OnboardingFeatureRow: View {
    let icon: String
    let title: String
    let description: String

    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundStyle(.tint)
                .frame(width: 40)
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.headline)
                Text(description)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            Spacer()
        }
    }
}
