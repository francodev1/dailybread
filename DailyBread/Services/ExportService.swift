//
//  ExportService.swift
//  Daily Bread
//
//  Created on November 20, 2025.
//

import Foundation
import UIKit
import PDFKit

/// Serviço para exportação de sermões (TXT e PDF)
class ExportService {
    
    static let shared = ExportService()
    
    private init() {}
    
    // MARK: - Export as Text
    
    /// Exporta sermão como arquivo .txt
    func exportAsText(_ sermon: Sermon) -> URL? {
        let content = generateTextContent(sermon)
        
        guard let directory = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first else {
            return nil
        }
        
        let fileName = sanitizeFileName(sermon.title) + ".txt"
        let fileURL = directory.appendingPathComponent(fileName)
        
        do {
            try content.write(to: fileURL, atomically: true, encoding: .utf8)
            print("✅ Texto exportado: \(fileURL.lastPathComponent)")
            return fileURL
        } catch {
            print("❌ Erro ao exportar texto: \(error)")
            return nil
        }
    }
    
    // MARK: - Export as PDF
    
    /// Exporta sermão como PDF (versão MVP - texto simples)
    func exportAsPDF(_ sermon: Sermon) -> URL? {
        let content = generateTextContent(sermon)
        
        guard let directory = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first else {
            return nil
        }
        
        let fileName = sanitizeFileName(sermon.title) + ".pdf"
        let fileURL = directory.appendingPathComponent(fileName)
        
        // Configuração da página
        let pageSize = CGRect(x: 0, y: 0, width: 612, height: 792) // Letter size
        let renderer = UIGraphicsPDFRenderer(bounds: pageSize)
        
        let pdfData = renderer.pdfData { context in
            context.beginPage()
            
            let textRect = CGRect(
                x: 50,
                y: 50,
                width: pageSize.width - 100,
                height: pageSize.height - 100
            )
            
            let paragraphStyle = NSMutableParagraphStyle()
            paragraphStyle.alignment = .left
            paragraphStyle.lineSpacing = 5
            
            let attributes: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: 12),
                .paragraphStyle: paragraphStyle
            ]
            
            content.draw(in: textRect, withAttributes: attributes)
        }
        
        do {
            try pdfData.write(to: fileURL)
            print("✅ PDF exportado: \(fileURL.lastPathComponent)")
            return fileURL
        } catch {
            print("❌ Erro ao exportar PDF: \(error)")
            return nil
        }
    }
    
    // MARK: - Export as Advanced PDF (Future)
    
    /// Versão avançada do PDF com formatação rica
    /// TODO: Implementar em versão futura com melhor layout
    func exportAsAdvancedPDF(_ sermon: Sermon) -> URL? {
        // Implementação futura com:
        // - Cabeçalho estilizado
        // - Tipografia melhor
        // - Cores da marca
        // - Quebras de página inteligentes
        return exportAsPDF(sermon)
    }
    
    // MARK: - Helpers
    
    private func generateTextContent(_ sermon: Sermon) -> String {
        var content = """
        \(sermon.title)
        ═══════════════════════════════════════
        
        \(sermon.content)
        
        """
        
        if !sermon.bibleReferences.isEmpty {
            content += """
            
            ───────────────────────────────────────
            Referências Bíblicas:
            """
            sermon.bibleReferences.forEach { ref in
                content += "\n• \(ref.formattedReference)"
                if let text = ref.text {
                    content += "\n  \"\(text)\""
                }
            }
        }
        
        if !sermon.tags.isEmpty {
            content += "\n\n───────────────────────────────────────\n"
            content += "Tags: \(sermon.tags.joined(separator: ", "))"
        }
        
        content += """
        
        
        ───────────────────────────────────────
        Criado em: \(sermon.createdAt.formatted(date: .long, time: .shortened))
        Atualizado em: \(sermon.updatedAt.formatted(date: .long, time: .shortened))
        
        Gerado por Daily Bread
        """
        
        return content
    }
    
    private func sanitizeFileName(_ name: String) -> String {
        let invalidCharacters = CharacterSet(charactersIn: ":/\\?%*|\"<>")
        return name
            .components(separatedBy: invalidCharacters)
            .joined(separator: "_")
            .trimmingCharacters(in: .whitespacesAndNewlines)
    }
}
