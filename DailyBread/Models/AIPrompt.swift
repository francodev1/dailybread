//
//  AIPrompt.swift
//  Daily Bread
//
//  Created on November 20, 2025.
//

import Foundation

/// Modelo para comunicação com IA (GPT/Claude)
struct AIPrompt: Codable {
    var topic: String
    var audienceType: AudienceType
    var sermonStyle: SermonStyle
    var duration: SermonDuration
    var bibleVersion: String
    var additionalContext: String?
    
    enum AudienceType: String, Codable, CaseIterable {
        case general = "Público Geral"
        case youth = "Jovens"
        case children = "Crianças"
        case adults = "Adultos"
        case seniors = "Terceira Idade"
    }
    
    enum SermonStyle: String, Codable, CaseIterable {
        case expository = "Expositivo"
        case topical = "Temático"
        case narrative = "Narrativo"
        case devotional = "Devocional"
    }
    
    enum SermonDuration: String, Codable, CaseIterable {
        case short = "10-15 minutos"
        case medium = "20-30 minutos"
        case long = "40-60 minutos"
    }
    
    init(
        topic: String = "",
        audienceType: AudienceType = .general,
        sermonStyle: SermonStyle = .expository,
        duration: SermonDuration = .medium,
        bibleVersion: String = "NVI",
        additionalContext: String? = nil
    ) {
        self.topic = topic
        self.audienceType = audienceType
        self.sermonStyle = sermonStyle
        self.duration = duration
        self.bibleVersion = bibleVersion
        self.additionalContext = additionalContext
    }
    
    /// Gera o prompt formatado para enviar à IA
    func generatePrompt() -> String {
        var prompt = """
        Crie um sermão cristão sobre o tema: \(topic)
        
        Público-alvo: \(audienceType.rawValue)
        Estilo: \(sermonStyle.rawValue)
        Duração: \(duration.rawValue)
        Versão da Bíblia: \(bibleVersion)
        """
        
        if let context = additionalContext, !context.isEmpty {
            prompt += "\n\nContexto adicional: \(context)"
        }
        
        prompt += """
        
        
        Por favor, estruture o sermão com:
        - Título impactante
        - Introdução envolvente
        - 3-4 pontos principais
        - Conclusão com aplicação prática
        - Referências bíblicas relevantes
        """
        
        return prompt
    }
}

/// Resposta da IA
struct AIResponse: Codable {
    let content: String
    let bibleReferences: [BibleReference]
    let suggestedTags: [String]
    
    init(content: String, bibleReferences: [BibleReference] = [], suggestedTags: [String] = []) {
        self.content = content
        self.bibleReferences = bibleReferences
        self.suggestedTags = suggestedTags
    }
}
