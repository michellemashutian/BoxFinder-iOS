//
//  BoxFinderApp.swift
//  BoxFinder
//
//  Created by shutianma on 2026/2/9.
//

import SwiftUI

@main
struct BoxFinderApp: App {
    let coreDataStack = CoreDataStack.shared
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(\.managedObjectContext, coreDataStack.viewContext)
                .onAppear {
                    UIApplication.shared.applicationIconBadgeNumber = 0
                }
        }
    }
}
