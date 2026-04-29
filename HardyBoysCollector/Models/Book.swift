internal import CoreData
import Foundation

@objc(Book)
final class Book: NSManagedObject {}

extension Book {
  @nonobjc public class func fetchRequest() -> NSFetchRequest<Book> {
    NSFetchRequest<Book>(entityName: "Book")
  }

  @NSManaged public var number: Int16
  @NSManaged public var title: String
  @NSManaged public var owned: Bool
  @NSManaged public var coverJPEG: Data?
  @NSManaged public var coverUpdatedAt: Date?
}

