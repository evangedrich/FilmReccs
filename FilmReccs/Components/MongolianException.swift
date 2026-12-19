//
//  MongolianException.swift
//  FilmReccs
//
//  Created by Evan Gedrich Pintado on 3/14/26.
//

import SwiftUI
import Foundation

extension String {
    var isMongolian: Bool {
        let mongolianRange = CharacterSet(charactersIn: "\u{1800}"..."\u{18AF}")
        return self.rangeOfCharacter(from: mongolianRange) != nil
    }
}

struct MongolianText: View {
    let text: String
    var font: Font = .headline
    var columnWidth: CGFloat = 40 // The "thickness" of each vertical line
    var spacing: CGFloat = 0    // Gap between columns (words)

    /// The title the bottom padding was originally tuned against (ASINCFF).
    /// Titles whose longest column is longer/shorter than this one get
    /// proportionally more/less space, keeping the same gap below.
    private static let referenceTitle = "ᠰᠢᠷ᠎ᠠ ᠨᠣᠬᠠᠢ ᠶᠢᠨ ᠲᠠᠮᠤ"

    /// Rendered lengths of the longest column of this title and of the reference title.
    @State private var titleLength: CGFloat = 0
    @State private var referenceLength: CGFloat = 0

    private var lengthDelta: CGFloat { titleLength - referenceLength }

    private var words: [String] {
        Self.words(in: text)
    }

    private static func words(in text: String) -> [String] {
        text.split(separator: " ").map(String.init)
    }

    /// Hidden, unrotated stack of words whose width equals the longest column's vertical length.
    private func measuredLength(of words: [String]) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            ForEach(words, id: \.self) { Text($0).font(font) }
        }
        .fixedSize()
    }

    var body: some View {
        HStack(alignment: .top, spacing: spacing) {
            ForEach(words, id: \.self) { word in
                Text(word)
                    .font(font)
                    .fixedSize() // Prevents horizontal wrapping before rotation
                    .rotationEffect(.degrees(90), anchor: .topLeading)
                    .frame(width: columnWidth, alignment: .topLeading)
                    // The magic: Offset moves the text back into the narrow frame
                    .offset(x: columnWidth)
            }
        }
        .padding(.bottom, max(0, columnWidth + 10 + lengthDelta))
        .background {
            // Measure this title against the reference title in the same font
            HStack(spacing: 0) {
                measuredLength(of: words)
                    .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { titleLength = $0 }
                measuredLength(of: Self.words(in: Self.referenceTitle))
                    .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { referenceLength = $0 }
            }
            .hidden()
        }
    }
}



extension String {
    func substring(from: Int, to: Int) -> String? {
        guard from >= 0 && to < self.count && from <= to else { return nil }
        let start = self.index(self.startIndex, offsetBy: from)
        let end = self.index(self.startIndex, offsetBy: to)
        return String(self[start...end])
    }
}
