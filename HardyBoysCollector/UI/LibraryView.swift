internal import CoreData
import Foundation
import SwiftUI

struct LibraryView: View {
  @Environment(\.managedObjectContext) private var context
  @StateObject private var vm = LibraryViewModel()
  @State private var didAutoFetchCovers = false

  @FetchRequest(
    sortDescriptors: [NSSortDescriptor(keyPath: \Book.number, ascending: true)],
    animation: .default
  )
  private var books: FetchedResults<Book>

  private var filteredBooks: [Book] {
    switch vm.filter {
    case .all:
      return Array(books)
    case .owned:
      return books.filter { $0.owned }
    case .missing:
      return books.filter { !$0.owned }
    }
  }

  private var progressText: String {
    let owned = books.filter(\.owned).count
    return "\(owned) / \(books.count)"
  }

  var body: some View {
    NavigationStack {
      ZStack {
        LinearGradient(colors: [Theme.bg0, Theme.bg1], startPoint: .top, endPoint: .bottom)
          .ignoresSafeArea()

        ScrollView {
          VStack(spacing: 14) {
            header

            LazyVGrid(
              columns: [GridItem(.adaptive(minimum: 110), spacing: 12, alignment: .top)],
              spacing: 12
            ) {
              ForEach(filteredBooks, id: \.objectID) { book in
                BookGridCell(book: book) {
                  vm.toggleOwned(book, in: context)
                }
                .contextMenu {
                  Button("Refetch cover") {
                    Task { await vm.refetchCover(for: book, in: context) }
                  }

                  if let url = Self.openLibrarySearchURL(for: book) {
                    Link("Go to book link", destination: url)
                  }

                  Button("Clear cover") {
                    vm.clearCover(for: book, in: context)
                  }
                }
              }
            }
            .transaction { txn in
              // Avoid subtle flashing as Core Data changes stream in.
              txn.animation = nil
            }
            .padding(.horizontal, 14)
            .padding(.bottom, 20)
          }
          .padding(.top, 8)
        }
      }
      .navigationTitle("Hardy Boys")
      .navigationBarTitleDisplayMode(.inline)
      .toolbarBackground(Theme.bg0, for: .navigationBar)
      .toolbarColorScheme(.dark, for: .navigationBar)
      .toolbar {
        ToolbarItem(placement: .topBarTrailing) {
          Menu {
            Picker("Filter", selection: $vm.filter) {
              ForEach(LibraryViewModel.Filter.allCases) { f in
                Text(f.rawValue).tag(f)
              }
            }
          } label: {
            Label("Filter", systemImage: "line.3.horizontal.decrease.circle")
          }
        }
      }
      .task(id: books.count) {
        guard !didAutoFetchCovers else { return }
        guard books.contains(where: { $0.coverJPEG == nil && $0.coverUpdatedAt == nil }) else { return }
        didAutoFetchCovers = true
        await vm.downloadAllMissingCoversOnLaunch(for: Array(books), in: context)
      }
    }
  }

  private var header: some View {
    VStack(spacing: 12) {
      HStack(alignment: .firstTextBaseline) {
        VStack(alignment: .leading, spacing: 4) {
          Text("Collection")
            .font(.title2.weight(.semibold))
            .foregroundStyle(.white)

          Text("Progress: \(progressText)")
            .font(.subheadline)
            .foregroundStyle(.white.opacity(0.72))
        }

        Spacer()
      }
      .padding(.horizontal, 14)

      if let error = vm.lastCoverDownloadError {
        Text(error)
          .font(.footnote)
          .foregroundStyle(Color.red.opacity(0.9))
          .padding(.horizontal, 14)
      }
    }
  }

  private static func openLibrarySearchURL(for book: Book) -> URL? {
    var comps = URLComponents(string: "https://openlibrary.org/search")!
    let q = "\(book.title) Franklin W. Dixon"
    comps.queryItems = [
      URLQueryItem(name: "q", value: q),
    ]
    return comps.url
  }
}

