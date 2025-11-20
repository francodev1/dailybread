//
//  BibleAPIService.swift
//  Daily Bread
//
//  Created on November 20, 2025.
//

import Foundation
import Combine

/// Serviço para buscar versículos e textos bíblicos
/// 
/// APIs Sugeridas:
/// 1. Bible API (https://bible-api.com) - Gratuita, sem autenticação
/// 2. API.Bible (https://scripture.api.bible) - Requer API Key, mais completa
/// 3. Bolls Life (https://bolls.life/api) - Gratuita, múltiplas traduções
class BibleAPIService: ObservableObject {
    
    static let shared = BibleAPIService()
    
    // MARK: - Configuration
    private let baseURL = "https://bible-api.com"
    
    private init() {}
    
    // MARK: - Fetch Verse
    
    /// Busca um versículo específico da Bíblia
    /// - Parameters:
    ///   - reference: Referência bíblica (ex: "João 3:16")
    ///   - version: Versão da Bíblia (padrão: "almeida")
    func fetchVerse(reference: String, version: String = "almeida") async throws -> BibleVerse {
        // Mock para desenvolvimento
        return try await mockFetchVerse(reference: reference)
        
        // Implementação real:
        /*
        let urlString = "\(baseURL)/\(reference)?translation=\(version)"
        guard let url = URL(string: urlString.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? "") else {
            throw BibleAPIError.invalidURL
        }
        
        let (data, response) = try await URLSession.shared.data(from: url)
        
        guard let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 else {
            throw BibleAPIError.invalidResponse
        }
        
        let bibleResponse = try JSONDecoder().decode(BibleAPIResponse.self, from: data)
        return BibleVerse(
            reference: bibleResponse.reference,
            text: bibleResponse.text,
            translation: version
        )
        */
    }
    
    /// Busca múltiplos versículos
    func fetchVerses(references: [String], version: String = "almeida") async throws -> [BibleVerse] {
        try await withThrowingTaskGroup(of: BibleVerse.self) { group in
            for reference in references {
                group.addTask {
                    try await self.fetchVerse(reference: reference, version: version)
                }
            }
            
            var verses: [BibleVerse] = []
            for try await verse in group {
                verses.append(verse)
            }
            return verses
        }
    }
    
    /// Busca versículo do dia
    func fetchVerseOfTheDay() async throws -> BibleVerse {
        // Lista de versículos inspiradores
        let inspirationalVerses = [
            "João 3:16",
            "Filipenses 4:13",
            "Romanos 8:28",
            "Salmos 23:1",
            "Provérbios 3:5-6"
        ]
        
        let randomVerse = inspirationalVerses.randomElement() ?? "João 3:16"
        return try await fetchVerse(reference: randomVerse)
    }
    
    // MARK: - Search
    
    /// Busca versículos por palavra-chave
    func search(query: String, version: String = "almeida") async throws -> [BibleVerse] {
        // Mock - implementar busca real com API apropriada
        return []
    }
    
    // MARK: - Mock Methods
    
    private func mockFetchVerse(reference: String) async throws -> BibleVerse {
        try await Task.sleep(nanoseconds: 500_000_000)
        
        let mockTexts: [String: String] = [
            "joão 3:16": "Porque Deus amou o mundo de tal maneira que deu o seu Filho unigênito, para que todo aquele que nele crê não pereça, mas tenha a vida eterna.",
            "filipenses 4:13": "Posso todas as coisas naquele que me fortalece.",
            "romanos 8:28": "Sabemos que todas as coisas cooperam para o bem daqueles que amam a Deus, daqueles que são chamados segundo o seu propósito.",
            "salmos 23:1": "O Senhor é o meu pastor; nada me faltará.",
            "efésios 2:8": "Porque pela graça sois salvos, mediante a fé; e isto não vem de vós; é dom de Deus."
        ]
        
        let normalizedRef = reference.lowercased().trimmingCharacters(in: .whitespaces)
        let text = mockTexts[normalizedRef] ?? "Texto bíblico de \(reference)"
        
        return BibleVerse(
            reference: reference,
            text: text,
            translation: "NVI"
        )
    }
}

// MARK: - Models

struct BibleVerse: Identifiable, Codable {
    let id: UUID
    let reference: String
    let text: String
    let translation: String
    
    init(id: UUID = UUID(), reference: String, text: String, translation: String) {
        self.id = id
        self.reference = reference
        self.text = text
        self.translation = translation
    }
}

private struct BibleAPIResponse: Codable {
    let reference: String
    let text: String
    let translation_id: String?
    let translation_name: String?
}

// MARK: - Errors

enum BibleAPIError: LocalizedError {
    case invalidURL
    case invalidResponse
    case verseNotFound
    case networkError
    
    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "URL inválida"
        case .invalidResponse:
            return "Resposta inválida da API"
        case .verseNotFound:
            return "Versículo não encontrado"
        case .networkError:
            return "Erro de conexão"
        }
    }
}
