import Foundation
import UIKit

final class CoverService {
  struct OpenLibrarySearchResponse: Decodable {
    struct Doc: Decodable {
      let cover_i: Int?
    }
    let docs: [Doc]
  }

  func fetchCoverThumbnailJPEG(title: String) async throws -> Data? {
    guard let coverID = try await lookupCoverID(title: title) else { return nil }
    let url = URL(string: "https://covers.openlibrary.org/b/id/\(coverID)-M.jpg")!
    let (data, response) = try await URLSession.shared.data(from: url)
    guard (response as? HTTPURLResponse)?.statusCode == 200 else { return nil }

    guard let image = UIImage(data: data) else { return nil }
    let thumb = image.resizedToFit(maxSize: CGSize(width: 120, height: 180))
    return thumb.jpegData(compressionQuality: 0.68)
  }

  private func lookupCoverID(title: String) async throws -> Int? {
    let variants = Self.searchVariants(for: title)

    // Try a few increasingly broad queries. Open Library is inconsistent about punctuation and authorship.
    let attempts: [[URLQueryItem]] = variants.flatMap { t in
      [
        [ // strict
          .init(name: "title", value: t),
          .init(name: "author", value: "Franklin W. Dixon"),
          .init(name: "limit", value: "5"),
        ],
        [ // title only
          .init(name: "title", value: t),
          .init(name: "limit", value: "5"),
        ],
        [ // free-form query
          .init(name: "q", value: "\(t) Hardy Boys"),
          .init(name: "limit", value: "5"),
        ],
      ]
    }

    for queryItems in attempts {
      var comps = URLComponents(string: "https://openlibrary.org/search.json")!
      comps.queryItems = queryItems
      guard let url = comps.url else { continue }

      let (data, response) = try await URLSession.shared.data(from: url)
      guard (response as? HTTPURLResponse)?.statusCode == 200 else { continue }

      let decoded = try JSONDecoder().decode(OpenLibrarySearchResponse.self, from: data)
      if let id = decoded.docs.compactMap(\.cover_i).first {
        return id
      }
    }

    return nil
  }

  private static func searchVariants(for title: String) -> [String] {
    var out: [String] = []
    out.append(title)

    // Normalize common punctuation differences (e.g. "Pirates' Hill" vs "Pirates Hill").
    let stripped = title
      .replacingOccurrences(of: "’", with: "'")
      .replacingOccurrences(of: "'", with: "")
      .replacingOccurrences(of: ":", with: "")
      .replacingOccurrences(of: "—", with: " ")
      .replacingOccurrences(of: "–", with: " ")
      .replacingOccurrences(of: "  ", with: " ")
      .trimmingCharacters(in: .whitespacesAndNewlines)

    if stripped != title { out.append(stripped) }

    // De-duplicate while preserving order.
    var seen = Set<String>()
    return out.filter { seen.insert($0).inserted }
  }
}

private extension UIImage {
  func resizedToFit(maxSize: CGSize) -> UIImage {
    guard size.width > 0, size.height > 0 else { return self }
    let scale = min(maxSize.width / size.width, maxSize.height / size.height, 1.0)
    let target = CGSize(width: floor(size.width * scale), height: floor(size.height * scale))

    let format = UIGraphicsImageRendererFormat()
    format.scale = 1
    format.opaque = true

    return UIGraphicsImageRenderer(size: target, format: format).image { _ in
      draw(in: CGRect(origin: .zero, size: target))
    }
  }
}

