//
//  IOS17TabView.swift
//  Hoshi Reader
//
//  Copyright © 2026 Manhhao.
//  SPDX-License-Identifier: GPL-3.0-or-later
//

import SwiftUI

/// The app's tabs built with `tabItem`, because `Tab` is iOS 18+.
struct IOS17TabView<Books: View, Dictionary: View, Statistics: View, Settings: View>: View {
    @Binding var selection: Int
    let books: Books
    let dictionary: Dictionary
    let statistics: Statistics
    let settings: Settings
    
    var body: some View {
        TabView(selection: $selection) {
            books
                .tabItem { Label("Books", systemImage: "books.vertical") }
                .tag(0)
            dictionary
                .tabItem { Label("Dictionary", systemImage: "character.magnify.ja") }
                .tag(1)
            statistics
                .tabItem { Label("Statistics", systemImage: "chart.bar.xaxis") }
                .tag(2)
            settings
                .tabItem { Label("Settings", systemImage: "gearshape") }
                .tag(3)
        }
    }
}
