import SwiftUI
import UIKit

struct BookGridCell: View {
  @ObservedObject var book: Book
  var toggleOwned: () -> Void

  var body: some View {
    Button(action: toggleOwned) {
      VStack(alignment: .leading, spacing: 10) {
        ZStack(alignment: .topTrailing) {
          ZStack(alignment: .bottomLeading) {
            cover
              .frame(height: 120)

            numberOverlay
          }
          // Clip *everything* (including overlays) to the cover corners.
          .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
          .overlay {
            RoundedRectangle(cornerRadius: 14, style: .continuous)
              .stroke(Theme.stroke, lineWidth: 1)
          }

          Image(systemName: book.owned ? "checkmark.circle.fill" : "circle")
            .font(.system(size: 18, weight: .semibold))
            .symbolRenderingMode(.palette)
            .foregroundStyle(book.owned ? Theme.accent : .white.opacity(0.55), Theme.bg0)
            .padding(8)
        }

        Text(book.title)
          .font(.caption)
          .foregroundStyle(.white.opacity(0.78))
          .lineLimit(2)
          .multilineTextAlignment(.leading)
          .frame(maxWidth: .infinity, alignment: .leading)
      }
      .padding(12)
      .background(Theme.card)
      .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
      .overlay {
        RoundedRectangle(cornerRadius: 16, style: .continuous)
          .stroke(Theme.stroke, lineWidth: 1)
      }
    }
    .buttonStyle(.plain)
  }

  private var numberOverlay: some View {
    Text("#\(book.number)")
      .font(.subheadline.weight(.semibold))
      .foregroundStyle(.white.opacity(0.94))
      .padding(6)
      .background {
        TopRightRoundedShape(radius: 10)
          .fill(.thinMaterial.opacity(0.6))
      }
      .overlay {
        TopRightRoundedShape(radius: 10)
          .stroke(Theme.stroke, lineWidth: 1)
      }
  }

  @ViewBuilder
  private var cover: some View {
    if let data = book.coverJPEG, let ui = UIImage(data: data) {
      Image(uiImage: ui)
        .resizable()
        .scaledToFill()
    } else {
      ZStack {
        LinearGradient(
          colors: [Theme.accent2.opacity(0.55), Theme.accent.opacity(0.35), Theme.bg0],
          startPoint: .topLeading,
          endPoint: .bottomTrailing
        )

        Image(systemName: "book.closed")
          .font(.system(size: 24, weight: .semibold))
          .foregroundStyle(.white.opacity(0.85))
      }
    }
  }
}

private struct TopRightRoundedShape: Shape {
  var radius: CGFloat = 10

  func path(in rect: CGRect) -> Path {
    let r = min(radius, rect.width / 2, rect.height / 2)
    var p = Path()
    p.move(to: CGPoint(x: rect.minX, y: rect.minY))
    p.addLine(to: CGPoint(x: rect.maxX - r, y: rect.minY))
    p.addQuadCurve(to: CGPoint(x: rect.maxX, y: rect.minY + r), control: CGPoint(x: rect.maxX, y: rect.minY))
    p.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
    p.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
    p.closeSubpath()
    return p
  }
}
