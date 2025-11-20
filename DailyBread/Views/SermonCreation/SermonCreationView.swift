//
//  SermonCreationView.swift
//  Daily Bread
//
//  Created on November 20, 2025.
//

import SwiftUI

struct SermonCreationView: View {
    @StateObject private var viewModel = SermonCreationViewModel()
    @Environment(\.dismiss) private var dismiss
    
    @State private var showGeneratedSermon = false
    
    var body: some View {
        NavigationStack {
            ZStack {
                AppTheme.Colors.background
                    .ignoresSafeArea()
                
                if viewModel.isGenerating {
                    generatingView
                } else if let sermon = viewModel.generatedSermon {
                    generatedSermonPreview(sermon: sermon)
                } else {
                    creationForm
                }
            }
            .navigationTitle("Criar Sermão")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancelar") {
                        dismiss()
                    }
                }
            }
            .alert("Erro", isPresented: .init(
                get: { viewModel.errorMessage != nil },
                set: { if !$0 { viewModel.errorMessage = nil } }
            )) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(viewModel.errorMessage ?? "")
            }
        }
    }
    
    // MARK: - Creation Form
    
    private var creationForm: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: AppTheme.Spacing.lg) {
                // Header
                VStack(alignment: .leading, spacing: AppTheme.Spacing.sm) {
                    Image(systemName: "sparkles")
                        .font(.largeTitle)
                        .foregroundColor(AppTheme.Colors.primary)
                    
                    Text("Conte à IA sobre o que será seu sermão")
                        .font(AppTheme.Typography.title3)
                        .foregroundColor(AppTheme.Colors.textPrimary)
                    
                    Text("Preencha os campos abaixo e a IA criará um sermão personalizado para você")
                        .font(AppTheme.Typography.callout)
                        .foregroundColor(AppTheme.Colors.textSecondary)
                }
                .padding(AppTheme.Spacing.md)
                
                // Topic
                FormSection(title: "Tema do Sermão") {
                    TextField("Ex: A Graça de Deus", text: $viewModel.prompt.topic)
                        .textFieldStyle(CustomTextFieldStyle())
                }
                
                // Audience
                FormSection(title: "Público-Alvo") {
                    Picker("Público", selection: $viewModel.prompt.audienceType) {
                        ForEach(AIPrompt.AudienceType.allCases, id: \.self) { type in
                            Text(type.rawValue).tag(type)
                        }
                    }
                    .pickerStyle(.menu)
                    .padding()
                    .background(Color.white)
                    .cornerRadius(AppTheme.CornerRadius.md)
                }
                
                // Style
                FormSection(title: "Estilo") {
                    Picker("Estilo", selection: $viewModel.prompt.sermonStyle) {
                        ForEach(AIPrompt.SermonStyle.allCases, id: \.self) { style in
                            Text(style.rawValue).tag(style)
                        }
                    }
                    .pickerStyle(.segmented)
                }
                
                // Duration
                FormSection(title: "Duração") {
                    Picker("Duração", selection: $viewModel.prompt.duration) {
                        ForEach(AIPrompt.SermonDuration.allCases, id: \.self) { duration in
                            Text(duration.rawValue).tag(duration)
                        }
                    }
                    .pickerStyle(.segmented)
                }
                
                // Additional Context
                FormSection(title: "Contexto Adicional (Opcional)") {
                    TextEditor(text: Binding(
                        get: { viewModel.prompt.additionalContext ?? "" },
                        set: { viewModel.prompt.additionalContext = $0.isEmpty ? nil : $0 }
                    ))
                    .frame(height: 100)
                    .padding(AppTheme.Spacing.sm)
                    .background(Color.white)
                    .cornerRadius(AppTheme.CornerRadius.md)
                }
                
                // Generate Button
                Button(action: generateSermon) {
                    Label("Gerar Sermão", systemImage: "sparkles")
                        .font(AppTheme.Typography.bodyBold)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(viewModel.canGenerate ? AppTheme.Colors.primary : AppTheme.Colors.textSecondary)
                        .cornerRadius(AppTheme.CornerRadius.md)
                }
                .disabled(!viewModel.canGenerate)
                .padding(.top, AppTheme.Spacing.md)
            }
            .padding(AppTheme.Spacing.md)
        }
    }
    
    // MARK: - Generating View
    
    private var generatingView: some View {
        VStack(spacing: AppTheme.Spacing.xl) {
            ProgressView()
                .progressViewStyle(CircularProgressViewStyle(tint: AppTheme.Colors.primary))
                .scaleEffect(1.5)
            
            Text("Gerando seu sermão...")
                .font(AppTheme.Typography.title3)
                .foregroundColor(AppTheme.Colors.textPrimary)
            
            Text("A IA está criando um sermão personalizado baseado nas suas preferências")
                .font(AppTheme.Typography.body)
                .foregroundColor(AppTheme.Colors.textSecondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, AppTheme.Spacing.xl)
        }
    }
    
    // MARK: - Generated Sermon Preview
    
    private func generatedSermonPreview(sermon: Sermon) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: AppTheme.Spacing.lg) {
                // Success header
                VStack(spacing: AppTheme.Spacing.md) {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 50))
                        .foregroundColor(AppTheme.Colors.accent)
                    
                    Text("Sermão Gerado!")
                        .font(AppTheme.Typography.title2)
                        .foregroundColor(AppTheme.Colors.textPrimary)
                    
                    Text("Você pode editar este sermão depois de salvá-lo")
                        .font(AppTheme.Typography.callout)
                        .foregroundColor(AppTheme.Colors.textSecondary)
                        .multilineTextAlignment(.center)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, AppTheme.Spacing.lg)
                
                // Sermon preview
                VStack(alignment: .leading, spacing: AppTheme.Spacing.md) {
                    Text(sermon.title)
                        .font(AppTheme.Typography.title2)
                        .foregroundColor(AppTheme.Colors.textPrimary)
                    
                    Divider()
                    
                    Text(sermon.content)
                        .font(AppTheme.Typography.body)
                        .foregroundColor(AppTheme.Colors.textPrimary)
                        .lineLimit(15)
                    
                    if !sermon.bibleReferences.isEmpty {
                        Divider()
                        
                        VStack(alignment: .leading, spacing: AppTheme.Spacing.sm) {
                            Text("Referências Bíblicas:")
                                .font(AppTheme.Typography.bodyBold)
                            
                            ForEach(sermon.bibleReferences.prefix(3)) { ref in
                                Text("• \(ref.formattedReference)")
                                    .font(AppTheme.Typography.callout)
                                    .foregroundColor(AppTheme.Colors.textSecondary)
                            }
                        }
                    }
                }
                .padding(AppTheme.Spacing.md)
                .background(Color.white)
                .cornerRadius(AppTheme.CornerRadius.md)
                
                // Actions
                VStack(spacing: AppTheme.Spacing.md) {
                    Button(action: saveAndClose) {
                        Text("Salvar Sermão")
                            .font(AppTheme.Typography.bodyBold)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(AppTheme.Colors.primary)
                            .cornerRadius(AppTheme.CornerRadius.md)
                    }
                    
                    Button(action: regenerate) {
                        Text("Gerar Novamente")
                            .font(AppTheme.Typography.body)
                            .foregroundColor(AppTheme.Colors.primary)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.white)
                            .cornerRadius(AppTheme.CornerRadius.md)
                            .overlay(
                                RoundedRectangle(cornerRadius: AppTheme.CornerRadius.md)
                                    .stroke(AppTheme.Colors.primary, lineWidth: 1)
                            )
                    }
                }
            }
            .padding(AppTheme.Spacing.md)
        }
    }
    
    // MARK: - Actions
    
    private func generateSermon() {
        Task {
            await viewModel.generateSermon()
        }
    }
    
    private func regenerate() {
        Task {
            await viewModel.regenerate()
        }
    }
    
    private func saveAndClose() {
        viewModel.saveSermon()
        dismiss()
    }
}

// MARK: - Form Section

struct FormSection<Content: View>: View {
    let title: String
    let content: Content
    
    init(title: String, @ViewBuilder content: () -> Content) {
        self.title = title
        self.content = content()
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: AppTheme.Spacing.sm) {
            Text(title)
                .font(AppTheme.Typography.bodyBold)
                .foregroundColor(AppTheme.Colors.textPrimary)
            
            content
        }
    }
}

// MARK: - Custom Text Field Style

struct CustomTextFieldStyle: TextFieldStyle {
    func _body(configuration: TextField<Self._Label>) -> some View {
        configuration
            .padding()
            .background(Color.white)
            .cornerRadius(AppTheme.CornerRadius.md)
    }
}

// MARK: - Preview

#Preview {
    SermonCreationView()
}
