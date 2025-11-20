//
//  Sermon.swift
//  Daily Bread
//
//  Created on November 20, 2025.
//

import Foundation

/// Modelo principal de Sermão
struct Sermon: Identifiable, Codable {
    let id: UUID
    var title: String
    var content: String
    var bibleReferences: [BibleReference]
    var tags: [String]
    var createdAt: Date
    var updatedAt: Date
    var isFavorite: Bool
    
    init(
        id: UUID = UUID(),
        title: String = "",
        content: String = "",
        bibleReferences: [BibleReference] = [],
        tags: [String] = [],
        createdAt: Date = Date(),
        updatedAt: Date = Date(),
        isFavorite: Bool = false
    ) {
        self.id = id
        self.title = title
        self.content = content
        self.bibleReferences = bibleReferences
        self.tags = tags
        self.createdAt = createdAt
        self.updatedAt = updatedAt
        self.isFavorite = isFavorite
    }
}

// MARK: - Preview Helpers
extension Sermon {
    static let preview = Sermon(
        title: "A Graça de Deus",
        content: "A graça de Deus é suficiente para nós em todo tempo...",
        bibleReferences: [BibleReference.preview],
        tags: ["Graça", "Fé", "Salvação"],
        isFavorite: true
    )
    
    static let previews: [Sermon] = [
        Sermon(
            title: "A Graça de Deus",
            content: "A graça de Deus é suficiente...",
            tags: ["Graça", "Fé"],
            isFavorite: true
        ),
        Sermon(
            title: "O Amor do Pai",
            content: "O amor de Deus é eterno...",
            tags: ["Amor", "Pai"],
            isFavorite: false
        ),
        Sermon(
            title: "Esperança em Cristo",
            content: "Nossa esperança está firmada...",
            tags: ["Esperança", "Cristo"],
            isFavorite: true
        )
    ]
}
