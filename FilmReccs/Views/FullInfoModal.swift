//
//  FullInfoModal.swift
//  FilmReccs
//
//  Created by Evan Gedrich Pintado on 3/3/26.
//

import SwiftUI

struct FullInfoModal: View {
    let movie: MovieEntry
    @Binding var isPresented: Bool
    @Namespace private var modalNamespace

    /// Half the height of a body-font line — half the old blank-line gap between paragraphs.
    private var paragraphSpacing: CGFloat {
        UIFont.preferredFont(forTextStyle: .body).lineHeight / 2
    }

    private var paragraphs: [String] {
        movie.info
            .components(separatedBy: "\n\n")
            .filter { !$0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
    }

    /// Renders a paragraph, converting <i>/<b> tags to inline markdown.
    private func paragraphText(_ paragraph: String) -> Text {
        let markdown = paragraph
            .replacingOccurrences(of: "<i>", with: "*")
            .replacingOccurrences(of: "</i>", with: "*")
            .replacingOccurrences(of: "<b>", with: "**")
            .replacingOccurrences(of: "</b>", with: "**")
        if let attributed = try? AttributedString(markdown: markdown, options: .init(interpretedSyntax: .inlineOnlyPreservingWhitespace)) {
            return Text(attributed)
        }
        return Text(paragraph)
    }

    var body: some View {
        ZStack {
            Rectangle().fill(.ultraThinMaterial).ignoresSafeArea()
            
            VStack(spacing: 30) {
                if movie.title.original.isMongolian {
                    MongolianText(
                        text: movie.title.original,
                        font: .title2,
                        columnWidth: 56
                    )
                } else {
                    Text(movie.title.original)
                        .font(.title2)
                        .bold()
                }
                
                ScrollView {
                    // Paragraphs are separated by blank lines; render them as separate
                    // Text views spaced at half a line instead of a full blank line.
                    VStack(alignment: .leading, spacing: paragraphSpacing) {
                        ForEach(Array(paragraphs.enumerated()), id: \.offset) { _, paragraph in
                            paragraphText(paragraph)
                                .font(.body)
                                .lineSpacing(0)
                                .multilineTextAlignment(.leading)
                        }
                    }

                    if !movie.genre.isEmpty {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 15) {
                                ForEach(movie.genre, id: \.self) { genre in
                                    Text(genre.uppercased())
                                        .font(.caption)
                                        .padding(.horizontal, 20)
                                        .padding(.vertical, 10)
                                        .background(
                                            Capsule()
                                                .fill(Color.white.opacity(0.15))
                                        )
                                }
                            }
                            .frame(minWidth: 1000)
                        }
                        .frame(maxWidth: .infinity, alignment: .center)
                        .padding(.top, 20)
                    }
                }
                .frame(maxWidth: 1000)
                
                Button("Close") {
                    isPresented = false
                }
                .prefersDefaultFocus(true, in: modalNamespace)
            }
            .padding(60)
            .focusScope(modalNamespace)
        }
    }
}
