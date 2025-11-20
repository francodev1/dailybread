//
//  AIService.swift
//  Daily Bread
//
//  Created on November 20, 2025.
//

import Foundation

/// Serviço de integração com IA (GPT-4, Claude, etc)
@MainActor
class AIService: ObservableObject {
    
    static let shared = AIService()
    
    // MARK: - Configuration
    private let apiKey: String
    private let baseURL = "https://api.openai.com/v1/chat/completions"
    
    private init() {
        // TODO: Mover para arquivo de configuração seguro ou variável de ambiente
        self.apiKey = "" // Configure sua API Key aqui
    }
    
    // MARK: - Generate Sermon
    
    /// Gera um sermão usando IA baseado no prompt fornecido
    func generateSermon(from prompt: AIPrompt) async throws -> AIResponse {
        // Mock para desenvolvimento - remover em produção
        if apiKey.isEmpty {
            return try await mockGenerateSermon(from: prompt)
        }
        
        let requestBody = createRequestBody(from: prompt)
        
        guard let url = URL(string: baseURL) else {
            throw AIServiceError.invalidURL
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.addValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        request.addValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try JSONEncoder().encode(requestBody)
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse else {
            throw AIServiceError.invalidResponse
        }
        
        guard httpResponse.statusCode == 200 else {
            throw AIServiceError.httpError(statusCode: httpResponse.statusCode)
        }
        
        let openAIResponse = try JSONDecoder().decode(OpenAIResponse.self, from: data)
        
        guard let content = openAIResponse.choices.first?.message.content else {
            throw AIServiceError.noContent
        }
        
        return parseResponse(content: content)
    }
    
    // MARK: - Chat with AI
    
    /// Chat interativo com IA para refinamento de sermões
    func chat(message: String, context: String? = nil) async throws -> String {
        // Mock para desenvolvimento
        if apiKey.isEmpty {
            return mockChatResponse(for: message)
        }
        
        // Implementação real aqui
        return "Resposta da IA em desenvolvimento"
    }
    
    // MARK: - Private Helpers
    
    private func createRequestBody(from prompt: AIPrompt) -> OpenAIRequest {
        let systemMessage = """
        Você é um assistente especializado em ajudar pastores e pregadores cristãos a criar sermões impactantes e biblicamente fundamentados.
        """
        
        return OpenAIRequest(
            model: "gpt-4",
            messages: [
                OpenAIMessage(role: "system", content: systemMessage),
                OpenAIMessage(role: "user", content: prompt.generatePrompt())
            ],
            temperature: 0.7,
            maxTokens: 2000
        )
    }
    
    private func parseResponse(content: String) -> AIResponse {
        // TODO: Implementar parsing inteligente de referências bíblicas
        // Por enquanto, retorna o conteúdo bruto
        return AIResponse(
            content: content,
            bibleReferences: [],
            suggestedTags: []
        )
    }
    
    // MARK: - Mock Methods (Desenvolvimento)
    
    private func mockGenerateSermon(from prompt: AIPrompt) async throws -> AIResponse {
        // Simula delay de rede
        try await Task.sleep(nanoseconds: 2_000_000_000)
        
        let mockContent = """
        # \(prompt.topic)
        
        ## Introdução
        A graça de Deus é um tema central em toda a Escritura. Desde o Jardim do Éden até a cruz de Cristo, vemos a mão amorosa de Deus estendida à humanidade.
        
        ## 1. A Graça nos Salva
        "Porque pela graça sois salvos, mediante a fé" (Efésios 2:8). Não há nada que possamos fazer para merecer a salvação.
        
        ## 2. A Graça nos Sustenta
        Em momentos de dificuldade, a graça de Deus é suficiente. Paulo aprendeu isso quando orou pela remoção do seu espinho na carne.
        
        ## 3. A Graça nos Transforma
        A verdadeira graça não nos deixa como estamos. Ela nos molda à imagem de Cristo.
        
        ## Conclusão
        Vivamos como recipientes da graça divina, compartilhando esse amor com todos ao nosso redor.
        """
        
        let mockReferences = [
            BibleReference(book: "Efésios", chapter: 2, verseStart: 8, verseEnd: 9),
            BibleReference(book: "2 Coríntios", chapter: 12, verseStart: 9)
        ]
        
        return AIResponse(
            content: mockContent,
            bibleReferences: mockReferences,
            suggestedTags: ["Graça", "Salvação", "Fé"]
        )
    }
    
    private func mockChatResponse(for message: String) -> String {
        return "Excelente ponto! Considere adicionar uma ilustração prática sobre esse tema."
    }
}

// MARK: - API Models

private struct OpenAIRequest: Codable {
    let model: String
    let messages: [OpenAIMessage]
    let temperature: Double
    let maxTokens: Int
    
    enum CodingKeys: String, CodingKey {
        case model, messages, temperature
        case maxTokens = "max_tokens"
    }
}

private struct OpenAIMessage: Codable {
    let role: String
    let content: String
}

private struct OpenAIResponse: Codable {
    let choices: [Choice]
    
    struct Choice: Codable {
        let message: OpenAIMessage
    }
}

// MARK: - Errors

enum AIServiceError: LocalizedError {
    case invalidURL
    case invalidResponse
    case httpError(statusCode: Int)
    case noContent
    case networkError
    
    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "URL inválida"
        case .invalidResponse:
            return "Resposta inválida do servidor"
        case .httpError(let code):
            return "Erro HTTP: \(code)"
        case .noContent:
            return "Nenhum conteúdo recebido"
        case .networkError:
            return "Erro de conexão"
        }
    }
}
