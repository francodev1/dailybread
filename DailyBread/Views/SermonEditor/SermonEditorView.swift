//
//  SermonEditorView.swift
//  Daily Bread
//
//  Created on November 20, 2025.
//

import SwiftUI

struct SermonEditorView: View {
    @StateObject private var viewModel: SermonEditorViewModel
    @Environment(\.dismiss) private var dismiss
    
    @State private var showExportSheet = false
    @State private var showShareSheet = false
    @State private var shareURL: URL?
    
    init(sermon: Sermon) {
        _viewModel = StateObject(wrappedValue: SermonEditorViewModel(sermon: sermon))
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                AppTheme.Colors.background
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: AppTheme.Spacing.lg) {
                        // Title
                        TextEditor(text: $viewModel.sermon.title)
                            .font(AppTheme.Typography.title2)
                            .foregroundColor(AppTheme.Colors.textPrimary)
                            .frame(minHeight: 60)
                            .padding(AppTheme.Spacing.md)
                            .background(Color.white)
                            .cornerRadius(AppTheme.CornerRadius.md)
                            .overlay(
                                Group {
                                    if viewModel.sermon.title.isEmpty {
                                        Text("Título do Sermão")
                                            .font(AppTheme.Typography.title2)
                                            .foregroundColor(AppTheme.Colors.textSecondary.opacity(0.5))
                                            .padding(AppTheme.Spacing.md)
                                            .allowsHitTesting(false)
                                    }
                                },
                                alignment: .topLeading
                            )
                        
                        // Content
                        TextEditor(text: $viewModel.sermon.content)
                            .font(AppTheme.Typography.body)
                            .foregroundColor(AppTheme.Colors.textPrimary)
                            .frame(minHeight: 400)
                            .padding(AppTheme.Spacing.md)
                            .background(Color.white)
                            .cornerRadius(AppTheme.CornerRadius.md)
                            .overlay(
                                Group {
                                    if viewModel.sermon.content.isEmpty {
                                        Text("Escreva seu sermão aqui...")
                                            .font(AppTheme.Typography.body)
                                            .foregroundColor(AppTheme.Colors.textSecondary.opacity(0.5))
                                            .padding(AppTheme.Spacing.md)
                                            .allowsHitTesting(false)
                                    }
                                },
                                alignment: .topLeading
                            )
                        
                        // Statistics
                        statisticsCard
                        
                        // Bible References
                        bibleReferencesSection
                        
                        // Tags
                        tagsSection
                    }
                    .padding(AppTheme.Spacing.md)
                }
            }
            .navigationTitle("Editar Sermão")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Fechar") {
                        viewModel.autoSave()
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    HStack(spacing: AppTheme.Spacing.md) {
                        Button(action: { viewModel.toggleFavorite() }) {
                            Image(systemName: viewModel.sermon.isFavorite ? "star.fill" : "star")
                                .foregroundColor(viewModel.sermon.isFavorite ? AppTheme.Colors.gold : AppTheme.Colors.textSecondary)
                        }
                        
                        Menu {
                            Button(action: exportAsText) {
                                Label("Exportar como Texto", systemImage: "doc.text")
                            }
                            
                            Button(action: exportAsPDF) {
                            Label("Exportar como PDF", systemImage: "doc.richtext")
                            }
                        } label: {
                            Image(systemName: "square.and.arrow.up")
                                .foregroundColor(AppTheme.Colors.primary)
                        }
                    }
                }
            }
            .sheet(isPresented: $showShareSheet) {
                if let url = shareURL {
                    ShareSheet(items: [url])
                }
            }
        }
    }
    
    // MARK: - Statistics Card
    
    private var statisticsCard: some View {
        HStack(spacing: AppTheme.Spacing.lg) {
            StatItem(
                icon: "textformat.abc",
                value: "\(viewModel.wordCount)",
                label: "Palavras"
            )
            
            Divider()
                .frame(height: 40)
            
            StatItem(
                icon: "character",
                value: "\(viewModel.characterCount)",
                label: "Caracteres"
            )
            
            Divider()
                .frame(height: 40)
            
            StatItem(
                icon: "clock",
                value: "\(viewModel.estimatedReadingTime) min",
                label: "Leitura"
            )
        }
        .padding(AppTheme.Spacing.md)
        .background(Color.white)
        .cornerRadius(AppTheme.CornerRadius.md)
    }
    
    // MARK: - Bible References Section
    
    private var bibleReferencesSection: some View {
        VStack(alignment: .leading, spacing: AppTheme.Spacing.md) {
            HStack {
                Label("Referências Bíblicas", systemImage: "book.closed")
                    .font(AppTheme.Typography.bodyBold)
                    .foregroundColor(AppTheme.Colors.textPrimary)
                
                Spacer()
                
                Button(action: {}) {
                    Image(systemName: "plus.circle.fill")
                        .foregroundColor(AppTheme.Colors.primary)
                }
            }
            
            if viewModel.sermon.bibleReferences.isEmpty {
                Text("Nenhuma referência adicionada")
                    .font(AppTheme.Typography.callout)
                    .foregroundColor(AppTheme.Colors.textSecondary)
                    .padding()
            } else {
                VStack(spacing: AppTheme.Spacing.sm) {
                    ForEach(viewModel.sermon.bibleReferences) { reference in
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(reference.formattedReference)
                                    .font(AppTheme.Typography.bodyBold)
                                    .foregroundColor(AppTheme.Colors.textPrimary)
                                
                                if let text = reference.text {
                                    Text(text)
                                        .font(AppTheme.Typography.caption)
                                        .foregroundColor(AppTheme.Colors.textSecondary)
                                        .lineLimit(2)
                                }
                            }
                            
                            Spacer()
                            
                            Button(action: { viewModel.removeBibleReference(reference) }) {
                                Image(systemName: "xmark.circle.fill")
                                    .foregroundColor(AppTheme.Colors.textSecondary.opacity(0.5))
                            }
                        }
                        .padding(AppTheme.Spacing.sm)
                        .background(AppTheme.Colors.lightGray)
                        .cornerRadius(AppTheme.CornerRadius.sm)
                    }
                }
            }
        }
        .padding(AppTheme.Spacing.md)
        .background(Color.white)
        .cornerRadius(AppTheme.CornerRadius.md)
    }
    
    // MARK: - Tags Section
    
    private var tagsSection: some View {
        VStack(alignment: .leading, spacing: AppTheme.Spacing.md) {
            Label("Tags", systemImage: "tag")
                .font(AppTheme.Typography.bodyBold)
                .foregroundColor(AppTheme.Colors.textPrimary)
            
            if viewModel.sermon.tags.isEmpty {
                Text("Nenhuma tag adicionada")
                    .font(AppTheme.Typography.callout)
                    .foregroundColor(AppTheme.Colors.textSecondary)
            } else {
                FlowLayout(spacing: AppTheme.Spacing.sm) {
                    ForEach(viewModel.sermon.tags, id: \.self) { tag in
                        TagChip(tag: tag) {
                            viewModel.removeTag(tag)
                        }
                    }
                }
            }
        }
        .padding(AppTheme.Spacing.md)
        .background(Color.white)
        .cornerRadius(AppTheme.CornerRadius.md)
    }
    
    // MARK: - Actions
    
    private func exportAsText() {
        if let url = viewModel.exportAsText() {
            shareURL = url
            showShareSheet = true
        }
    }
    
    private func exportAsPDF() {
        if let url = viewModel.exportAsPDF() {
            shareURL = url
            showShareSheet = true
        }
    }
}

// MARK: - Supporting Views

struct StatItem: View {
    let icon: String
    let value: String
    let label: String
    
    var body: some View {
        VStack(spacing: 4) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundColor(AppTheme.Colors.primary)
            
            Text(value)
                .font(AppTheme.Typography.bodyBold)
                .foregroundColor(AppTheme.Colors.textPrimary)
            
            Text(label)
                .font(AppTheme.Typography.caption)
                .foregroundColor(AppTheme.Colors.textSecondary)
        }
        .frame(maxWidth: .infinity)
    }
}

struct TagChip: View {
    let tag: String
    let onDelete: () -> Void
    
    var body: some View {
        HStack(spacing: 4) {
            Text(tag)
                .font(AppTheme.Typography.callout)
                .foregroundColor(AppTheme.Colors.primary)
            
            Button(action: onDelete) {
                Image(systemName: "xmark.circle.fill")
                    .font(.caption)
                    .foregroundColor(AppTheme.Colors.textSecondary)
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 6)
        .background(AppTheme.Colors.primary.opacity(0.1))
        .cornerRadius(AppTheme.CornerRadius.sm)
    }
}

// MARK: - Flow Layout (Tags)

struct FlowLayout: Layout {
    var spacing: CGFloat = 8
    
    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let result = FlowResult(in: proposal.replacingUnspecifiedDimensions().width, subviews: subviews, spacing: spacing)
        return result.size
    }
    
    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let result = FlowResult(in: bounds.width, subviews: subviews, spacing: spacing)
        for (index, subview) in subviews.enumerated() {
            subview.place(at: CGPoint(x: bounds.minX + result.frames[index].minX, y: bounds.minY + result.frames[index].minY), proposal: .unspecified)
        }
    }
    
    struct FlowResult {
        var frames: [CGRect] = []
        var size: CGSize = .zero
        
        init(in maxWidth: CGFloat, subviews: Subviews, spacing: CGFloat) {
            var x: CGFloat = 0
            var y: CGFloat = 0
            var lineHeight: CGFloat = 0
            
            for subview in subviews {
                let size = subview.sizeThatFits(.unspecified)
                
                if x + size.width > maxWidth && x > 0 {
                    x = 0
                    y += lineHeight + spacing
                    lineHeight = 0
                }
                
                frames.append(CGRect(x: x, y: y, width: size.width, height: size.height))
                lineHeight = max(lineHeight, size.height)
                x += size.width + spacing
            }
            
            self.size = CGSize(width: maxWidth, height: y + lineHeight)
        }
    }
}

// MARK: - Share Sheet

struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]
    
    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }
    
    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}

// MARK: - Preview

#Preview {
    SermonEditorView(sermon: Sermon.preview)
}
