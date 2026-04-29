import Foundation

enum SeedBooks {
  struct SeedBook: Codable, Hashable {
    let number: Int
    let title: String
  }

  static func loadFromBundle() throws -> [SeedBook] {
    guard let url = Bundle.main.url(forResource: "hardy_boys_mystery_stories", withExtension: "json") else {
      throw NSError(domain: "SeedBooks", code: 1, userInfo: [NSLocalizedDescriptionKey: "Missing hardy_boys_mystery_stories.json in bundle"])
    }
    let data = try Data(contentsOf: url)
    let decoded = try JSONDecoder().decode([SeedBook].self, from: data)
    return decoded.sorted { $0.number < $1.number }
  }
}

