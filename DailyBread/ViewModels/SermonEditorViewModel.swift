//
//  SermonEditorViewModel.swift
//  Daily Bread
//
//  Created on November 20, 2025.
//

import Foundation
import Combine
import SwiftUI

@MainActor
class SermonEditorViewModel: ObservableObject {
    
    // MARK: - Published Properties
    @Published var sermon: Sermon
    @Published var isSaving: Bool = false
    @Published var showExportOptions: Bool = false
    @Published var exportedFileURL: URL?
    
    // MARK: - Dependencies
    private let persistenceService = PersistenceService.shared
    private let exportService = ExportService.shared
    
    // MARK: - Initialization
    init(sermon: Sermon) {
        self.sermon = sermon
    }
    
    // MARK: - Actions
    
    /// Salva mudanças no sermão
    func save() {
        isSaving = true
        persistenceService.updateSermon(sermon)
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            self.isSaving = false
        }
    }
    
    /// Auto-save (chamado ao sair da tela)
    func autoSave() {
        persistenceService.updateSermon(sermon)
    }
    
    /// Toggle favorito
    func toggleFavorite() {
        sermon.isFavorite.toggle()
        save()
    }
    
    /// Adiciona referência bíblica
    func addBibleReference(_ reference: BibleReference) {
        sermon.bibleReferences.append(reference)
        save()
    }
    
    /// Remove referência bíblica
    func removeBibleReference(_ reference: BibleReference) {
        sermon.bibleReferences.removeAll { $0.id == reference.id }
        save()
    }
    
    /// Adiciona tag
    func addTag(_ tag: String) {
        let trimmed = tag.trimmingCharacters(in: .whitespaces)
        if !trimmed.isEmpty && !sermon.tags.contains(trimmed) {
            sermon.tags.append(trimmed)
            save()
        }
    }
    
    /// Remove tag
    func removeTag(_ tag: String) {
        sermon.tags.removeAll { $0 == tag }
        save()
    }
    
    // MARK: - Export
    
    /// Exporta como texto
    func exportAsText() -> URL? {
        exportedFileURL = exportService.exportAsText(sermon)
        return exportedFileURL
    }
    
    /// Exporta como PDF
    func exportAsPDF() -> URL? {
        exportedFileURL = exportService.exportAsPDF(sermon)
        return exportedFileURL
    }
    
    // MARK: - Statistics
    
    var wordCount: Int {
        sermon.content.components(separatedBy: .whitespacesAndNewlines)
            .filter { !$0.isEmpty }
            .count
    }
    
    var characterCount: Int {
        sermon.content.count
    }
    
    var estimatedReadingTime: Int {
        // Média de 200 palavras por minuto
        max(1, wordCount / 200)
    }
}
