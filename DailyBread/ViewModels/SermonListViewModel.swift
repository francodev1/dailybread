//
//  SermonListViewModel.swift
//  Daily Bread
//
//  Created on November 20, 2025.
//

import Foundation
import Combine
import SwiftUI

@MainActor
class SermonListViewModel: ObservableObject {
    
    // MARK: - Published Properties
    @Published var sermons: [Sermon] = []
    @Published var searchText: String = ""
    @Published var filterOption: FilterOption = .all
    @Published var isLoading: Bool = false
    
    // MARK: - Dependencies
    private let persistenceService = PersistenceService.shared
    
    // MARK: - Computed Properties
    var filteredSermons: [Sermon] {
        var result = sermons
        
        // Filtro de busca
        if !searchText.isEmpty {
            result = result.filter { sermon in
                sermon.title.localizedCaseInsensitiveContains(searchText) ||
                sermon.content.localizedCaseInsensitiveContains(searchText) ||
                sermon.tags.contains(where: { $0.localizedCaseInsensitiveContains(searchText) })
            }
        }
        
        // Filtro de tipo
        switch filterOption {
        case .all:
            break
        case .favorites:
            result = result.filter { $0.isFavorite }
        case .recent:
            result = Array(result.prefix(10))
        }
        
        return result
    }
    
    var isEmpty: Bool {
        sermons.isEmpty
    }
    
    // MARK: - Initialization
    init() {
        loadSermons()
    }
    
    // MARK: - Actions
    
    func loadSermons() {
        sermons = persistenceService.sermons
    }
    
    func deleteSermon(_ sermon: Sermon) {
        persistenceService.deleteSermon(sermon)
        loadSermons()
    }
    
    func deleteSermons(at offsets: IndexSet) {
        persistenceService.deleteSermons(at: offsets)
        loadSermons()
    }
    
    func toggleFavorite(_ sermon: Sermon) {
        persistenceService.toggleFavorite(sermon)
        loadSermons()
    }
    
    func refresh() async {
        isLoading = true
        try? await Task.sleep(nanoseconds: 500_000_000)
        loadSermons()
        isLoading = false
    }
    
    // MARK: - Filter Options
    enum FilterOption: String, CaseIterable {
        case all = "Todos"
        case favorites = "Favoritos"
        case recent = "Recentes"
    }
}
