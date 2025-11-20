//
//  PersistenceService.swift
//  Daily Bread
//
//  Created on November 20, 2025.
//

import Foundation
import Combine
import SwiftUI

/// Serviço de persistência local usando FileManager e UserDefaults
/// Para MVP, usamos JSON + FileManager. Para escala, migrar para CoreData
@MainActor
class PersistenceService: ObservableObject {
    
    static let shared = PersistenceService()
    
    // MARK: - Properties
    @Published var sermons: [Sermon] = []
    
    private let sermonsFileName = "sermons.json"
    private let preferencesKey = "userPreferences"
    
    private init() {
        loadSermons()
    }
    
    // MARK: - Sermons CRUD
    
    /// Carrega todos os sermões salvos
    func loadSermons() {
        guard let url = getDocumentsDirectory()?.appendingPathComponent(sermonsFileName) else {
            print("⚠️ Não foi possível acessar o diretório de documentos")
            return
        }
        
        guard FileManager.default.fileExists(atPath: url.path) else {
            print("📝 Nenhum sermão salvo ainda")
            sermons = []
            return
        }
        
        do {
            let data = try Data(contentsOf: url)
            sermons = try JSONDecoder().decode([Sermon].self, from: data)
            print("✅ \(sermons.count) sermões carregados")
        } catch {
            print("❌ Erro ao carregar sermões: \(error.localizedDescription)")
            sermons = []
        }
    }
    
    /// Salva todos os sermões
    func saveSermons() {
        guard let url = getDocumentsDirectory()?.appendingPathComponent(sermonsFileName) else {
            print("⚠️ Não foi possível acessar o diretório de documentos")
            return
        }
        
        do {
            let data = try JSONEncoder().encode(sermons)
            try data.write(to: url, options: .atomic)
            print("✅ Sermões salvos com sucesso")
        } catch {
            print("❌ Erro ao salvar sermões: \(error.localizedDescription)")
        }
    }
    
    /// Adiciona um novo sermão
    func addSermon(_ sermon: Sermon) {
        sermons.insert(sermon, at: 0)
        saveSermons()
    }
    
    /// Atualiza um sermão existente
    func updateSermon(_ sermon: Sermon) {
        if let index = sermons.firstIndex(where: { $0.id == sermon.id }) {
            var updatedSermon = sermon
            updatedSermon.updatedAt = Date()
            sermons[index] = updatedSermon
            saveSermons()
        }
    }
    
    /// Remove um sermão
    func deleteSermon(_ sermon: Sermon) {
        sermons.removeAll { $0.id == sermon.id }
        saveSermons()
    }
    
    /// Remove múltiplos sermões
    func deleteSermons(at offsets: IndexSet) {
        sermons.remove(atOffsets: offsets)
        saveSermons()
    }
    
    /// Toggle favorito
    func toggleFavorite(_ sermon: Sermon) {
        if let index = sermons.firstIndex(where: { $0.id == sermon.id }) {
            sermons[index].isFavorite.toggle()
            saveSermons()
        }
    }
    
    // MARK: - User Preferences
    
    /// Carrega preferências do usuário
    func loadPreferences() -> UserPreferences {
        guard let data = UserDefaults.standard.data(forKey: preferencesKey),
              let preferences = try? JSONDecoder().decode(UserPreferences.self, from: data) else {
            return UserPreferences()
        }
        return preferences
    }
    
    /// Salva preferências do usuário
    func savePreferences(_ preferences: UserPreferences) {
        if let data = try? JSONEncoder().encode(preferences) {
            UserDefaults.standard.set(data, forKey: preferencesKey)
        }
    }
    
    // MARK: - Helpers
    
    private func getDocumentsDirectory() -> URL? {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first
    }
    
    /// Exporta sermão como texto
    func exportAsText(_ sermon: Sermon) -> URL? {
        guard let directory = getDocumentsDirectory() else { return nil }
        
        let fileName = "\(sermon.title.replacingOccurrences(of: " ", with: "_")).txt"
        let fileURL = directory.appendingPathComponent(fileName)
        
        var content = """
        \(sermon.title)
        
        \(sermon.content)
        
        ---
        Criado em: \(sermon.createdAt.formatted(date: .long, time: .shortened))
        """
        
        if !sermon.bibleReferences.isEmpty {
            content += "\n\nReferências Bíblicas:\n"
            sermon.bibleReferences.forEach { ref in
                content += "- \(ref.formattedReference)\n"
            }
        }
        
        do {
            try content.write(to: fileURL, atomically: true, encoding: .utf8)
            return fileURL
        } catch {
            print("❌ Erro ao exportar texto: \(error)")
            return nil
        }
    }
}

// MARK: - UserDefaults Extension

extension UserDefaults {
    var hasCompletedOnboarding: Bool {
        get { bool(forKey: "hasCompletedOnboarding") }
        set { set(newValue, forKey: "hasCompletedOnboarding") }
    }
}
