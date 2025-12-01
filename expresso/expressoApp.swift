//
//  expressoApp.swift
//  expresso
//
//  Created by Freddy Song on 11/30/25.
//

import SwiftUI
import CoreData

@main
struct expressoApp: App {
    let persistenceController = PersistenceController.shared

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(\.managedObjectContext, persistenceController.container.viewContext)
        }
    }
}
