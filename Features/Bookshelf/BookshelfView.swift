//
//  BookshelfView.swift
//  Hoshi Reader
//
//  Copyright © 2026 Manhhao.
//  SPDX-License-Identifier: GPL-3.0-or-later
//

import SwiftUI
import EPUBKit
import UniformTypeIdentifiers

struct BookshelfView: View {
    @Environment(\.colorScheme) private var systemColorScheme
    @Environment(UserConfig.self) private var userConfig
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @State private var viewModel = BookshelfViewModel()
    @State private var settingsRoute: SettingsRoute?
    @State private var selectedTab = 0
    @State private var focusDictionarySearch = false
    @State private var setInitialTab = false
    @State private var fold: ShelfFold?
    @State private var isShelfVisible = false
    @State private var isSelecting = false
    @State private var dictionaryRoute = DictionaryRoute()
    @State private var sasayakiBook: BookMetadata?
    @State private var didLoadGDrive = false
    @State private var selectedBook: BookMetadata?
    @State private var skipSyncOnOpen = false
    @State private var readerWindow = ReaderWindow()
    @Binding var pendingImportURL: URL?
    @Binding var pendingRemoteImportURL: URL?
    @Binding var pendingLookup: String?
    @Binding var pendingTab: Int?
    
    var body: some View {
        TabView(selection: Binding(get: { selectedTab }, set: { newTab in
            if newTab == 1 && selectedTab == 1 {
                focusDictionarySearch.toggle()
            }
            selectedTab = newTab
        })) {
            Group {
                ZStack {
                    Color.clear
                        .onGeometryChange(for: ShelfGeometry.self) { proxy in
#if !NO_IOS27_SDK  // iOS 27 SDK (Xcode 27) only: skipped by the iOS 17 workflow build
                            if #available(iOS 27.1, *), let region = proxy.reservedRegions(kind: .division).first(where: { $0.isActive && $0.frame.height > $0.frame.width }) {
                                return ShelfGeometry(width: proxy.size.width, fold: ShelfFold(width: proxy.size.width, frame: region.frame))
                            }
#endif
                            return ShelfGeometry(width: proxy.size.width, fold: nil)
                        } action: { (old: ShelfGeometry, new: ShelfGeometry) in
                            shelfGeometryChanged(from: old, to: new)
                        }
                    ShelfCollectionView(
                        viewModel: viewModel,
                        fold: fold,
                        onRefresh: shelfRefresh,
                        onSelect: openBook,
                        onMatch: { sasayakiBook = $0 },
                        onSelectingChange: { selecting in
                            withAnimation {
                                isSelecting = selecting
                            }
                        }
                    )
                    .ignoresSafeArea()
                }
                .toolbar(isSelecting ? .hidden : .visible, for: .tabBar)
                .onDisappear {
                    isShelfVisible = false
                }
                .onReceive(NotificationCenter.default.publisher(for: SyncStorage.booksChangedNotification)) { _ in
                    viewModel.scheduleReload()
                }
                .onAppear {
                    isShelfVisible = true
                    viewModel.loadBooks()
                    Task {
                        if userConfig.enableSync, GoogleDriveAuth.shared.isAuthenticated(for: userConfig.syncProvider), !didLoadGDrive {
                            await viewModel.loadGoogleDriveBooks(suppressOfflineErrors: true)
                            didLoadGDrive = true
                        }
                    }
                }
                .fileImporter(
                    isPresented: $viewModel.isImporting,
                    allowedContentTypes: [.epub],
                    allowsMultipleSelection: true,
                    onCompletion: viewModel.importBooks
                )
                .sheet(item: $sasayakiBook) { book in
                    SasayakiMatchView(book: book, viewModel: viewModel)
                }
            }
            .tabItem { Label("Books", systemImage: "books.vertical") }
            .tag(0)
            
            Group {
                NavigationStack {
                    DictionarySearchView(
                        initialQuery: dictionaryRoute.query,
                        shouldFocus: focusDictionarySearch
                    )
                    .id(dictionaryRoute.id)
                }
            }
            .tabItem { Label("Dictionary", systemImage: "character.magnify.ja") }
            .tag(1)
            
            Group {
                StatisticsView()
            }
            .tabItem { Label("Statistics", systemImage: "chart.bar.xaxis") }
            .tag(2)
            
            Group {
                NavigationSplitView(columnVisibility: .constant(.all)) {
                    List(selection: $settingsRoute) {
                        NavigationLink(value: SettingsRoute.dictionaries) {
                            Label("Dictionaries", systemImage: "character.book.closed.ja")
                        }
                        NavigationLink(value: SettingsRoute.anki) {
                            Label("Anki", systemImage: "tray.full")
                        }
                        NavigationLink(value: SettingsRoute.appearance) {
                            Label("Appearance", systemImage: "paintpalette")
                        }
                        NavigationLink(value: SettingsRoute.advanced) {
                            Label("Advanced", systemImage: "gearshape.2")
                        }
                        
                        Section {
                            Link(destination: URL(string: "https://github.com/Manhhao/Hoshi-Reader/issues")!) {
                                Label("Report an Issue", systemImage: "exclamationmark.bubble")
                            }
                            .foregroundStyle(.tint)
                            NavigationLink(value: SettingsRoute.about) {
                                Label("About", systemImage: "info.circle")
                            }
                        }
                    }
                    .navigationTitle("Settings")
                } detail: {
                    NavigationStack {
                        switch settingsRoute {
                        case .dictionaries:
                            DictionaryView()
                        case .anki:
                            AnkiView()
                        case .appearance:
                            AppearanceView(userConfig: userConfig, showDismiss: false)
                        case .advanced:
                            AdvancedView()
                        case .about:
                            AboutView()
                        case nil:
                            EmptyView()
                        }
                    }
                    .id(settingsRoute)
                }
                .navigationSplitViewStyle(.balanced)
                .ignoresSafeArea(edges: .top)
                .onChange(of: horizontalSizeClass, initial: true) { _, sizeClass in
                    if case .regular? = sizeClass, case nil = settingsRoute {  // `if case`: C++ interop makes `==` on optionals untypeable here
                        settingsRoute = .appearance
                    }
                }
            }
            .tabItem { Label("Settings", systemImage: "gearshape") }
            .tag(3)
        }
        .onChange(of: selectedBook) { old, new in
            if let book = new {
                let presented = readerWindow.present(content: {
                    ReaderLoader(book: book, skipSyncOnOpen: skipSyncOnOpen)
                        .environment(userConfig)
                }) {
                    if selectedBook?.id == book.id {
                        selectedBook = nil
                    }
                }
                if !presented {
                    selectedBook = nil
                }
            } else if case .some = old {
                viewModel.loadBooks()
                readerWindow.dismiss()
            }
        }
        .onChange(of: pendingTab) { _, tab in
            if let tab {
                selectedBook = nil
                selectedTab = tab
                pendingTab = nil
            }
        }
        .onChange(of: pendingLookup) { _, text in
            if let text {
                selectedBook = nil
                selectedTab = 1
                dictionaryRoute = DictionaryRoute(query: text)
                pendingLookup = nil
            }
        }
        .onChange(of: pendingImportURL) { _, url in
            if let url {
                if ["colpkg", "apkg"].contains(url.pathExtension) {
                    do {
                        try AnkiSyncManager.shared.importBackup(from: url)
                    } catch {
                        viewModel.errorMessage = error.localizedDescription
                        viewModel.shouldShowError = true
                    }
                    viewModel.clearInbox()
                } else {
                    Task {
                        await viewModel.importBook(result: .success(url))
                        viewModel.clearInbox()
                    }
                }
                pendingImportURL = nil
            }
        }
        .onChange(of: pendingRemoteImportURL) { _, url in
            if let url {
                viewModel.importRemoteBook(from: url)
                pendingRemoteImportURL = nil
            }
        }
        .alert("Error", isPresented: $viewModel.shouldShowError) {
            Button("OK", role: .cancel) { }
        } message: {
            Text(viewModel.errorMessage)
        }
        .alert("", isPresented: $viewModel.shouldShowSuccess) {
            Button("OK", role: .cancel) { }
        } message: {
            Text(viewModel.successMessage)
        }
        .overlay {
            if viewModel.isSyncing {
                LoadingOverlay("Syncing...")
            }
            if viewModel.isDownloading {
                LoadingOverlay("Downloading EPUB...")
            }
            if let importBooksProgress = viewModel.importBooksProgress {
                LoadingOverlay(importBooksProgress)
            }
        }
        .onAppear {
            guard !setInitialTab else {
                return
            }
            
            selectedTab = userConfig.dictionaryTabDefault ? 1 : 0
            setInitialTab = true
        }
    }
    
    private func openBook(_ book: BookMetadata) {
        if book.epub == nil {
            viewModel.downloadBook(book) { downloaded in
                skipSyncOnOpen = GoogleDriveSyncManager.shared.errorMessage == nil
                selectedBook = downloaded
            }
        } else {
            viewModel.openTarget = nil
            skipSyncOnOpen = false
            selectedBook = book
        }
    }
}

private enum SettingsRoute: Hashable {
    case dictionaries
    case anki
    case appearance
    case advanced
    case about
}

private struct DictionaryRoute {
    let id = UUID()
    var query: String = ""
}

nonisolated private struct ShelfGeometry: Equatable {
    let width: CGFloat
    let fold: ShelfFold?
}

private extension BookshelfView {
    // Kept out of `body` for the same reason as shelfGeometryChanged below.
    var shelfRefresh: (() async -> Void)? {
        guard userConfig.enableSync, GoogleDriveAuth.shared.isAuthenticated(for: userConfig.syncProvider) else {
            return nil
        }
        return { await viewModel.loadGoogleDriveBooks() }
    }

    // Kept out of `body`: inside it, Swift 6.3 with C++ interop times out type-checking this logic.
    func shelfGeometryChanged(from old: ShelfGeometry, to new: ShelfGeometry) {
        var moved = false
        if let oldLeading = old.fold?.leading, let newLeading = new.fold?.leading {
            moved = oldLeading != newLeading
        }
        var animation: Animation? = nil
        if isShelfVisible && !moved && old.width == new.width {
            animation = .snappy
        }
        withAnimation(animation) {
            fold = new.fold
        }
    }
}
