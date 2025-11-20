//
//  UserPreferences.swift
//  Daily Bread
//
//  Created on November 20, 2025.
//

import Foundation

/// Preferências e dados do usuário
struct UserPreferences: Codable {
    var hasCompletedOnboarding: Bool
    var isSubscribed: Bool
    var preferredBibleVersion: String
    var defaultSermonStyle: AIPrompt.SermonStyle
    var darkModeEnabled: Bool
    var notificationsEnabled: Bool
    
    init(
        hasCompletedOnboarding: Bool = false,
        isSubscribed: Bool = false,
        preferredBibleVersion: String = "NVI",
        defaultSermonStyle: AIPrompt.SermonStyle = .expository,
        darkModeEnabled: Bool = false,
        notificationsEnabled: Bool = true
    ) {
        self.hasCompletedOnboarding = hasCompletedOnboarding
        self.isSubscribed = isSubscribed
        self.preferredBibleVersion = preferredBibleVersion
        self.defaultSermonStyle = defaultSermonStyle
        self.darkModeEnabled = darkModeEnabled
        self.notificationsEnabled = notificationsEnabled
    }
}
