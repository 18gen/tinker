import SwiftUI
import SwiftData
import FoundationModels
import TinkerCore

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Page.sortOrder) private var pages: [Page]
    @State private var pageState = PageState()
    @State private var selectedPageIndex = 0
    @State private var showThemePicker = false
    @State private var showAIBuild = false
    @State private var showTemplates = false
    private let aiModel = SystemLanguageModel.default

    private var currentPage: Page? {
        guard !pages.isEmpty, selectedPageIndex < pages.count else { return pages.first }
        return pages[selectedPageIndex]
    }

    private var currentBackgroundColor: Color {
        guard let page = currentPage else { return Color(hex: PaletteLibrary.all.first?.background ?? "#FFFFFF") }
        let palette = PaletteLibrary.all.first(where: { $0.id == page.theme.paletteId }) ?? PaletteLibrary.all[0]
        return Color(hex: palette.background)
    }

    var body: some View {
        NavigationStack {
            Group {
                if pages.isEmpty {
                    ProgressView()
                } else {
                    TabView(selection: $selectedPageIndex) {
                        ForEach(Array(pages.enumerated()), id: \.element.id) { index, page in
                            PageView(page: page, pageState: pageState)
                                .tag(index)
                        }
                    }
                    .tabViewStyle(.page(indexDisplayMode: pages.count > 1 ? .automatic : .never))
                }
            }
            .navigationTitle(currentPage?.title ?? "Tinker")
            .toolbar {
                if pageState.isEditing {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Done") {
                            pageState.exitBuildMode()
                        }
                        .fontWeight(.semibold)
                    }
                    ToolbarItem(placement: .primaryAction) {
                        Button {
                            pageState.showPiecePalette = true
                        } label: {
                            Image(systemName: "plus")
                        }
                    }
                    ToolbarItem(placement: .primaryAction) {
                        Button {
                            showThemePicker = true
                        } label: {
                            Image(systemName: "paintpalette")
                        }
                    }
                } else {
                    ToolbarItem(placement: .primaryAction) {
                        Menu {
                            Button {
                                pageState.enterBuildMode()
                            } label: {
                                Label("Build Mode", systemImage: "wrench.and.screwdriver")
                            }

                            Button {
                                showThemePicker = true
                            } label: {
                                Label("Theme", systemImage: "paintpalette")
                            }

                            Button {
                                showTemplates = true
                            } label: {
                                Label("Templates", systemImage: "square.grid.2x2")
                            }

                            if aiModel.isAvailable {
                                Button {
                                    showAIBuild = true
                                } label: {
                                    Label("Build with AI", systemImage: "sparkles")
                                }
                            }

                            Divider()

                            Section("Pages") {
                                Button {
                                    addPage()
                                } label: {
                                    Label("New Page", systemImage: "plus")
                                }
                                if pages.count > 1 {
                                    Button(role: .destructive) {
                                        deletePage()
                                    } label: {
                                        Label("Delete Page", systemImage: "trash")
                                    }
                                }
                            }

                            Divider()

                            Section("Quick Add") {
                                ForEach(PieceCategory.allCases, id: \.rawValue) { category in
                                    Menu(category.displayName) {
                                        ForEach(ComponentType.allCases.filter { $0.category == category }, id: \.rawValue) { type in
                                            Button {
                                                addComponent(type: type)
                                            } label: {
                                                Label(type.displayName, systemImage: type.iconName)
                                            }
                                        }
                                    }
                                }
                            }
                        } label: {
                            Image(systemName: "ellipsis.circle")
                        }
                    }
                }
            }
        }
        .background(currentBackgroundColor.ignoresSafeArea())
        .sheet(isPresented: $pageState.showPiecePalette) {
            PiecePaletteView { type in
                addComponent(type: type)
            }
        }
        .sheet(isPresented: $showThemePicker) {
            if let page = currentPage {
                ThemePickerView(page: page)
            }
        }
        .sheet(isPresented: $showAIBuild) {
            if let page = currentPage {
                AIBuildView(page: page)
            }
        }
        .sheet(isPresented: $showTemplates) {
            if let page = currentPage {
                TemplatePickerView(page: page)
            }
        }
        .task {
            DefaultPageBootstrap.ensureDefaultPage(
                in: modelContext.container
            )
        }
    }

    private func addComponent(type: ComponentType) {
        guard let page = currentPage else { return }
        let component = Component(
            type: type,
            sortOrder: page.nextSortOrder
        )
        component.page = page
        modelContext.insert(component)
        try? modelContext.save()
    }

    private func addPage() {
        let newPage = Page(
            title: "Page \(pages.count + 1)",
            sortOrder: (pages.map(\.sortOrder).max() ?? -1) + 1
        )
        modelContext.insert(newPage)
        try? modelContext.save()
        selectedPageIndex = pages.count - 1
    }

    private func deletePage() {
        guard let page = currentPage, pages.count > 1 else { return }
        modelContext.delete(page)
        try? modelContext.save()
        selectedPageIndex = max(0, selectedPageIndex - 1)
    }
}
