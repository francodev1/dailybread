//
//  BibleReference.swift
//  Daily Bread
//
//  Created on November 20, 2025.
//

import Foundation

/// Referência bíblica com livro, capítulo e versículo
struct BibleReference: Identifiable, Codable, Hashable {
    let id: UUID
    var book: String
    var chapter: Int
    var verseStart: Int
    var verseEnd: Int?
    var text: String?
    
    init(
        id: UUID = UUID(),
        book: String,
        chapter: Int,
        verseStart: Int,
        verseEnd: Int? = nil,
        text: String? = nil
    ) {
        self.id = id
        self.book = book
        self.chapter = chapter
        self.verseStart = verseStart
        self.verseEnd = verseEnd
        self.text = text
    }
    
    /// Retorna formatação legível: "João 3:16" ou "João 3:16-17"
    var formattedReference: String {
        if let verseEnd = verseEnd, verseEnd != verseStart {
            return "\(book) \(chapter):\(verseStart)-\(verseEnd)"
        }
        return "\(book) \(chapter):\(verseStart)"
    }
}

// MARK: - Preview Helpers
extension BibleReference {
    static let preview = BibleReference(
        book: "João",
        chapter: 3,
        verseStart: 16,
        text: "Porque Deus amou o mundo de tal maneira que deu o seu Filho unigênito..."
    )
    
    static let previews: [BibleReference] = [
        BibleReference(book: "João", chapter: 3, verseStart: 16),
        BibleReference(book: "Romanos", chapter: 8, verseStart: 28),
        BibleReference(book: "Salmos", chapter: 23, verseStart: 1, verseEnd: 6)
    ]
}
