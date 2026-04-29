internal import CoreData
import Foundation
internal import Combine

@MainActor
final class LibraryViewModel: ObservableObject {
  enum Filter: String, CaseIterable, Identifiable {
    case all = "All"
    case owned = "Owned"
    case missing = "Missing"

    var id: String { rawValue }
  }

  @Published var filter: Filter = .all
  @Published var isDownloadingCovers = false
  @Published var lastCoverDownloadError: String?

  private let coverService = CoverService()

  func toggleOwned(_ book: Book, in context: NSManagedObjectContext) {
    book.owned.toggle()
    save(context)
  }

  func downloadCoversIfNeeded(for books: [Book], in context: NSManagedObjectContext, limit: Int = 12) async {
    guard !isDownloadingCovers else { return }
    isDownloadingCovers = true
    lastCoverDownloadError = nil
    defer { isDownloadingCovers = false }

    let candidates = books
      .filter { $0.coverJPEG == nil && $0.coverUpdatedAt == nil }
      .prefix(limit)

    do {
      for book in candidates {
        guard book.coverJPEG == nil else { continue }
        let jpeg = try await coverService.fetchCoverThumbnailJPEG(title: book.title)
        book.coverJPEG = jpeg
        book.coverUpdatedAt = Date() // mark as attempted, even if nil
      }
      save(context) // save once per batch to reduce UI churn
    } catch {
      lastCoverDownloadError = error.localizedDescription
    }
  }

  func downloadAllMissingCoversOnLaunch(for books: [Book], in context: NSManagedObjectContext) async {
    // Keep this bounded so we don't hammer the network if Open Library is slow/down.
    let batchSize = 24
    let maxBatches = 10 // up to 240 attempts per launch

    for _ in 0..<maxBatches {
      if lastCoverDownloadError != nil { break }
      let remaining = books.filter { $0.coverJPEG == nil && $0.coverUpdatedAt == nil }
      if remaining.isEmpty { break }
      await downloadCoversIfNeeded(for: remaining, in: context, limit: batchSize)
      try? await Task.sleep(nanoseconds: 200_000_000) // 0.2s breather
    }
  }

  func refetchCover(for book: Book, in context: NSManagedObjectContext) async {
    // Clear the attempt marker so it's eligible for retry.
    book.coverJPEG = nil
    book.coverUpdatedAt = nil
    save(context)

    do {
      let jpeg = try await coverService.fetchCoverThumbnailJPEG(title: book.title)
      book.coverJPEG = jpeg
      book.coverUpdatedAt = Date() // mark attempted (even if nil)
      save(context)
    } catch {
      lastCoverDownloadError = error.localizedDescription
    }
  }

  func clearCover(for book: Book, in context: NSManagedObjectContext) {
    book.coverJPEG = nil
    book.coverUpdatedAt = nil
    save(context)
  }

  private func save(_ context: NSManagedObjectContext) {
    do {
      if context.hasChanges {
        try context.save()
      }
    } catch {
      assertionFailure("Save failed: \(error)")
    }
  }
}

