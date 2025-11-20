//
//  OnboardingView.swift
//  Daily Bread
//
//  Created on November 20, 2025.
//

import SwiftUI

struct OnboardingView: View {
    @State private var currentPage = 0
    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding = false
    @Environment(\.dismiss) private var dismiss
    
    let pages: [OnboardingPage] = [
        OnboardingPage(
            image: "sparkles",
            title: "Sermões com IA",
            description: "Crie sermões impactantes com a ajuda da inteligência artificial, baseados na Palavra de Deus"
        ),
        OnboardingPage(
            image: "book.closed",
            title: "Referências Bíblicas",
            description: "Acesse versículos e referências bíblicas instantaneamente para enriquecer suas mensagens"
        ),
        OnboardingPage(
            image: "square.and.arrow.up",
            title: "Exporte e Compartilhe",
            description: "Salve seus sermões em PDF ou texto e compartilhe com sua comunidade"
        )
    ]
    
    var body: some View {
        ZStack {
            // Background
            AppTheme.Colors.background
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Skip button
                HStack {
                    Spacer()
                    Button("Pular") {
                        completeOnboarding()
                    }
                    .font(AppTheme.Typography.callout)
                    .foregroundColor(AppTheme.Colors.textSecondary)
                    .padding()
                }
                
                // Content
                TabView(selection: $currentPage) {
                    ForEach(0..<pages.count, id: \.self) { index in
                        OnboardingPageView(page: pages[index])
                            .tag(index)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                
                // Page indicator
                HStack(spacing: 8) {
                    ForEach(0..<pages.count, id: \.self) { index in
                        Circle()
                            .fill(currentPage == index ? AppTheme.Colors.primary : AppTheme.Colors.lightGray)
                            .frame(width: 8, height: 8)
                            .animation(.easeInOut, value: currentPage)
                    }
                }
                .padding(.bottom, AppTheme.Spacing.lg)
                
                // Action button
                Button(action: {
                    if currentPage < pages.count - 1 {
                        withAnimation {
                            currentPage += 1
                        }
                    } else {
                        completeOnboarding()
                    }
                }) {
                    Text(currentPage < pages.count - 1 ? "Próximo" : "Começar")
                        .font(AppTheme.Typography.bodyBold)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(AppTheme.Colors.primary)
                        .cornerRadius(AppTheme.CornerRadius.md)
                }
                .padding(.horizontal, AppTheme.Spacing.lg)
                .padding(.bottom, AppTheme.Spacing.xl)
            }
        }
    }
    
    private func completeOnboarding() {
        hasCompletedOnboarding = true
        dismiss()
    }
}

// MARK: - Onboarding Page View

struct OnboardingPageView: View {
    let page: OnboardingPage
    
    var body: some View {
        VStack(spacing: AppTheme.Spacing.xl) {
            Spacer()
            
            // Icon
            Image(systemName: page.image)
                .font(.system(size: 80))
                .foregroundColor(AppTheme.Colors.primary)
                .padding(.bottom, AppTheme.Spacing.lg)
            
            // Title
            Text(page.title)
                .font(AppTheme.Typography.title1)
                .foregroundColor(AppTheme.Colors.textPrimary)
                .multilineTextAlignment(.center)
            
            // Description
            Text(page.description)
                .font(AppTheme.Typography.body)
                .foregroundColor(AppTheme.Colors.textSecondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, AppTheme.Spacing.xl)
            
            Spacer()
        }
    }
}

// MARK: - Models

struct OnboardingPage {
    let image: String
    let title: String
    let description: String
}

// MARK: - Preview

#Preview {
    OnboardingView()
}
