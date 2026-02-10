//
//  ContentView.swift
//  BoxFinder
//
//  Created by shutianma on 2026/2/9.
//

import SwiftUI

struct ContentView: View {
    var body: some View {
        TabView {
            BoxesListView()
                .tabItem {
                    Label("Boxes", systemImage: "archivebox.fill")
                }
            
            SearchView()
                .tabItem {
                    Label("Search", systemImage: "magnifyingglass.circle.fill")
                }
            
            SettingsView()
                .tabItem {
                    Label("Settings", systemImage: "gear")
                }
        }
    }
}

#Preview {
    ContentView()
        .environment(\.managedObjectContext, CoreDataStack.shared.viewContext)
}
