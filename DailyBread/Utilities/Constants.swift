//
//  Constants.swift
//  Daily Bread
//
//  Created on November 20, 2025.
//

import Foundation

enum Constants {
    
    // MARK: - API Keys
    enum API {
        static let openAIKey = "" // Configure sua chave
        static let revenueCatKey = "" // Configure sua chave
        static let bibleAPIKey = "" // Configure sua chave (se necessário)
    }
    
    // MARK: - URLs
    enum URLs {
        static let website = "https://dailybread.app"
        static let privacy = "https://dailybread.app/privacy"
        static let terms = "https://dailybread.app/terms"
        static let support = "mailto:suporte@dailybread.app"
    }
    
    // MARK: - Limits
    enum Limits {
        static let maxSermonsFreeTier = 3
        static let maxTagsPerSermon = 10
        static let maxTitleLength = 100
        static let maxContentLength = 50000
    }
    
    // MARK: - Keys
    enum StorageKeys {
        static let hasCompletedOnboarding = "hasCompletedOnboarding"
        static let isSubscribed = "isSubscribed"
        static let userPreferences = "userPreferences"
    }
}
