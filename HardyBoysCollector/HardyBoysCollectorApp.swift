import SwiftUI
internal import CoreData

@main
struct HardyBoysCollectorApp: App {
  @StateObject private var persistence = PersistenceController()

  var body: some Scene {
    WindowGroup {
      LibraryView()
        .environment(\.managedObjectContext, persistence.container.viewContext)
        .task {
          await persistence.seedIfNeeded()
        }
    }
  }
}

