//
//  SermonListView.swift
//  Daily Bread
//
//  Created on November 20, 2025.
//

import SwiftUI

struct SermonListView: View {
    @StateObject private var viewModel = SermonListViewModel()
    @State private var showingCreateSermon = false
    @State private var selectedSermon: Sermon?
    
    var body: some View {
        NavigationStack {
            ZStack {
                AppTheme.Colors.background
                    .ignoresSafeArea()
                
                if viewModel.isEmpty {
                    emptyStateView
                } else {
                    sermonsList
                }
            }
            .navigationTitle("Meus Sermões")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showingCreateSermon = true }) {
                        Image(systemName: "plus.circle.fill")
                            .font(.title2)
                            .foregroundColor(AppTheme.Colors.primary)
                    }
                }
            }
            .searchable(text: $viewModel.searchText, prompt: "Buscar sermões")
            .refreshable {
                await viewModel.refresh()
            }
            .sheet(isPresented: $showingCreateSermon) {
                SermonCreationView()
            }
            .sheet(item: $selectedSermon) { sermon in
                SermonEditorView(sermon: sermon)
            }
        }
    }
    
    // MARK: - Empty State
    
    private var emptyStateView: some View {
        VStack(spacing: AppTheme.Spacing.lg) {
            Image(systemName: "doc.text")
                .font(.system(size: 60))
                .foregroundColor(AppTheme.Colors.textSecondary.opacity(0.5))
            
            Text("Nenhum sermão ainda")
                .font(AppTheme.Typography.title2)
                .foregroundColor(AppTheme.Colors.textPrimary)
            
            Text("Crie seu primeiro sermão com a ajuda da IA")
                .font(AppTheme.Typography.body)
                .foregroundColor(AppTheme.Colors.textSecondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, AppTheme.Spacing.xl)
            
            Button(action: { showingCreateSermon = true }) {
                Label("Criar Sermão", systemImage: "sparkles")
                    .font(AppTheme.Typography.bodyBold)
                    .foregroundColor(.white)
                    .padding(.horizontal, AppTheme.Spacing.xl)
                    .padding(.vertical, AppTheme.Spacing.md)
                    .background(AppTheme.Colors.primary)
                    .cornerRadius(AppTheme.CornerRadius.md)
            }
            .padding(.top, AppTheme.Spacing.md)
        }
    }
    
    // MARK: - Sermons List
    
    private var sermonsList: some View {
        ScrollView {
            VStack(spacing: AppTheme.Spacing.md) {
                // Filter chips
                filterChips
                
                // Sermons
                LazyVStack(spacing: AppTheme.Spacing.md) {
                    ForEach(viewModel.filteredSermons) { sermon in
                        SermonCard(sermon: sermon)
                            .onTapGesture {
                                selectedSermon = sermon
                            }
                            .contextMenu {
                                Button(action: { viewModel.toggleFavorite(sermon) }) {
                                    Label(
                                        sermon.isFavorite ? "Remover dos Favoritos" : "Adicionar aos Favoritos",
                                        systemImage: sermon.isFavorite ? "star.slash" : "star"
                                    )
                                }
                                
                                Button(role: .destructive, action: { viewModel.deleteSermon(sermon) }) {
                                    Label("Excluir", systemImage: "trash")
                                }
                            }
                    }
                }
                .padding(.horizontal, AppTheme.Spacing.md)
            }
            .padding(.vertical, AppTheme.Spacing.md)
        }
    }
    
    // MARK: - Filter Chips
    
    private var filterChips: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: AppTheme.Spacing.sm) {
                ForEach(SermonListViewModel.FilterOption.allCases, id: \.self) { option in
                    FilterChip(
                        title: option.rawValue,
                        isSelected: viewModel.filterOption == option
                    )
                    .onTapGesture {
                        withAnimation {
                            viewModel.filterOption = option
                        }
                    }
                }
            }
            .padding(.horizontal, AppTheme.Spacing.md)
        }
    }
}

// MARK: - Sermon Card

struct SermonCard: View {
    let sermon: Sermon
    
    var body: some View {
        VStack(alignment: .leading, spacing: AppTheme.Spacing.sm) {
            HStack {
                Text(sermon.title)
                    .font(AppTheme.Typography.bodyBold)
                    .foregroundColor(AppTheme.Colors.textPrimary)
                    .lineLimit(2)
                
                Spacer()
                
                if sermon.isFavorite {
                    Image(systemName: "star.fill")
                        .font(.caption)
                        .foregroundColor(AppTheme.Colors.gold)
                }
            }
            
            Text(sermon.content)
                .font(AppTheme.Typography.callout)
                .foregroundColor(AppTheme.Colors.textSecondary)
                .lineLimit(3)
            
            HStack {
                // Date
                Label(
                    sermon.updatedAt.formatted(date: .abbreviated, time: .omitted),
                    systemImage: "calendar"
                )
                .font(AppTheme.Typography.caption)
                .foregroundColor(AppTheme.Colors.textSecondary)
                
                Spacer()
                
                // Tags
                if !sermon.tags.isEmpty {
                    HStack(spacing: 4) {
                        ForEach(sermon.tags.prefix(2), id: \.self) { tag in
                            Text(tag)
                                .font(AppTheme.Typography.caption2)
                                .foregroundColor(AppTheme.Colors.primary)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 4)
                                .background(AppTheme.Colors.primary.opacity(0.1))
                                .cornerRadius(6)
                        }
                        
                        if sermon.tags.count > 2 {
                            Text("+\(sermon.tags.count - 2)")
                                .font(AppTheme.Typography.caption2)
                                .foregroundColor(AppTheme.Colors.textSecondary)
                        }
                    }
                }
            }
        }
        .padding(AppTheme.Spacing.md)
        .background(Color.white)
        .cornerRadius(AppTheme.CornerRadius.md)
        .shadow(color: .black.opacity(0.05), radius: 8, y: 4)
    }
}

// MARK: - Filter Chip

struct FilterChip: View {
    let title: String
    let isSelected: Bool
    
    var body: some View {
        Text(title)
            .font(AppTheme.Typography.callout)
            .foregroundColor(isSelected ? .white : AppTheme.Colors.textPrimary)
            .padding(.horizontal, AppTheme.Spacing.md)
            .padding(.vertical, AppTheme.Spacing.sm)
            .background(isSelected ? AppTheme.Colors.primary : Color.white)
            .cornerRadius(AppTheme.CornerRadius.sm)
            .shadow(color: .black.opacity(0.05), radius: 4, y: 2)
    }
}

// MARK: - Preview

#Preview {
    SermonListView()
        .onAppear {
            // Mock data para preview
            let persistence = PersistenceService.shared
            if persistence.sermons.isEmpty {
                Sermon.previews.forEach { persistence.addSermon($0) }
            }
        }
}
