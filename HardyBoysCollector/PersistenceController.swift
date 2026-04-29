internal import Combine
internal import CoreData
import Foundation

@MainActor
final class PersistenceController: ObservableObject {
  let container: NSPersistentCloudKitContainer

  init(inMemory: Bool = false) {
    let model = Self.makeModel()
    container = NSPersistentCloudKitContainer(name: "HardyBoysCollector", managedObjectModel: model)

    if inMemory {
      container.persistentStoreDescriptions.first?.url = URL(fileURLWithPath: "/dev/null")
    }

    guard let description = container.persistentStoreDescriptions.first else {
      fatalError("Missing persistent store description")
    }

    description.setOption(true as NSNumber, forKey: NSPersistentHistoryTrackingKey)
    description.setOption(true as NSNumber, forKey: NSPersistentStoreRemoteChangeNotificationPostOptionKey)

    container.loadPersistentStores { _, error in
      if let error {
        fatalError("Unresolved error \(error)")
      }
    }

    container.viewContext.automaticallyMergesChangesFromParent = true
    container.viewContext.mergePolicy = NSMergeByPropertyObjectTrumpMergePolicy
  }

  func seedIfNeeded() async {
    let ctx = container.viewContext

    do {
      let fetch: NSFetchRequest<Book> = Book.fetchRequest()
      fetch.fetchLimit = 1
      let existing = try ctx.fetch(fetch)
      if !existing.isEmpty { return }

      let seeded = try SeedBooks.loadFromBundle()
      for s in seeded {
        let b = Book(context: ctx)
        b.number = Int16(s.number)
        b.title = s.title
        b.owned = false
        b.coverJPEG = nil
        b.coverUpdatedAt = nil
      }
      try ctx.save()
    } catch {
      assertionFailure("Seed failed: \(error)")
    }
  }

  private static func makeModel() -> NSManagedObjectModel {
    let model = NSManagedObjectModel()

    let book = NSEntityDescription()
    book.name = "Book"
    book.managedObjectClassName = NSStringFromClass(Book.self)

    let number = NSAttributeDescription()
    number.name = "number"
    number.attributeType = .integer16AttributeType
    number.isOptional = false
    number.defaultValue = 0

    let title = NSAttributeDescription()
    title.name = "title"
    title.attributeType = .stringAttributeType
    title.isOptional = false
    title.defaultValue = ""

    let owned = NSAttributeDescription()
    owned.name = "owned"
    owned.attributeType = .booleanAttributeType
    owned.isOptional = false
    owned.defaultValue = false

    let coverJPEG = NSAttributeDescription()
    coverJPEG.name = "coverJPEG"
    coverJPEG.attributeType = .binaryDataAttributeType
    coverJPEG.isOptional = true
    coverJPEG.allowsExternalBinaryDataStorage = true

    let coverUpdatedAt = NSAttributeDescription()
    coverUpdatedAt.name = "coverUpdatedAt"
    coverUpdatedAt.attributeType = .dateAttributeType
    coverUpdatedAt.isOptional = true

    book.properties = [number, title, owned, coverJPEG, coverUpdatedAt]

    model.entities = [book]
    return model
  }
}

