//
//  SermonCreationViewModel.swift
//  Daily Bread
//
//  Created on November 20, 2025.
//

import Foundation
import Combine

@MainActor
class SermonCreationViewModel: ObservableObject {
    
    // MARK: - Published Properties
    @Published var prompt = AIPrompt()
    @Published var generatedSermon: Sermon?
    @Published var isGenerating: Bool = false
    @Published var errorMessage: String?
    
    // MARK: - Dependencies
    private let aiService = AIService.shared
    private let persistenceService = PersistenceService.shared
    
    // MARK: - Validation
    var canGenerate: Bool {
        !prompt.topic.trimmingCharacters(in: .whitespaces).isEmpty
    }
    
    // MARK: - Actions
    
    /// Gera sermão com IA
    func generateSermon() async {
        guard canGenerate else { return }
        
        isGenerating = true
        errorMessage = nil
        
        do {
            let response = try await aiService.generateSermon(from: prompt)
            
            // Criar sermão a partir da resposta
            let sermon = Sermon(
                title: extractTitle(from: response.content),
                content: response.content,
                bibleReferences: response.bibleReferences,
                tags: response.suggestedTags
            )
            
            generatedSermon = sermon
            
        } catch {
            errorMessage = "Erro ao gerar sermão: \(error.localizedDescription)"
            print("❌ \(errorMessage ?? "")")
        }
        
        isGenerating = false
    }
    
    /// Salva o sermão gerado
    func saveSermon() {
        guard let sermon = generatedSermon else { return }
        persistenceService.addSermon(sermon)
    }
    
    /// Regenera o sermão com novos parâmetros
    func regenerate() async {
        generatedSermon = nil
        await generateSermon()
    }
    
    /// Reset do formulário
    func reset() {
        prompt = AIPrompt()
        generatedSermon = nil
        errorMessage = nil
    }
    
    // MARK: - Helpers
    
    private func extractTitle(from content: String) -> String {
        // Tenta extrair título do conteúdo (primeira linha ou # Title)
        let lines = content.components(separatedBy: .newlines)
        
        for line in lines {
            let trimmed = line.trimmingCharacters(in: .whitespaces)
            if trimmed.hasPrefix("#") {
                return trimmed.replacingOccurrences(of: "#", with: "").trimmingCharacters(in: .whitespaces)
            }
            if !trimmed.isEmpty && trimmed.count < 100 {
                return trimmed
            }
        }
        
        return prompt.topic
    }
}
