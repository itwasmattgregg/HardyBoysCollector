//
//  HardyBoysCollectorApp.swift
//  HardyBoysCollector
//
//  Created by Matt Gregg on 4/29/26.
//

import SwiftUI
import CoreData

@main
struct HardyBoysCollectorApp: App {
    let persistenceController = PersistenceController.shared

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(\.managedObjectContext, persistenceController.container.viewContext)
        }
    }
}
