//
//  PaywallView.swift
//  Daily Bread
//
//  Created on November 20, 2025.
//

import SwiftUI

struct PaywallView: View {
    @StateObject private var subscriptionService = SubscriptionService.shared
    @Environment(\.dismiss) private var dismiss
    
    @State private var selectedOffering: SubscriptionOffering?
    @State private var isPurchasing = false
    @State private var showError = false
    @State private var errorMessage = ""
    
    let isHardPaywall: Bool // true = não pode fechar, false = pode fechar
    
    var body: some View {
        ZStack {
            // Background gradient
            LinearGradient(
                colors: [AppTheme.Colors.teal, AppTheme.Colors.primary],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: AppTheme.Spacing.xl) {
                    // Close button (apenas soft paywall)
                    if !isHardPaywall {
                        HStack {
                            Spacer()
                            Button(action: { dismiss() }) {
                                Image(systemName: "xmark")
                                    .font(.title3)
                                    .foregroundColor(.white.opacity(0.8))
                                    .padding()
                            }
                        }
                    } else {
                        Spacer()
                            .frame(height: AppTheme.Spacing.lg)
                    }
                    
                    // Header
                    VStack(spacing: AppTheme.Spacing.md) {
                        Image(systemName: "crown.fill")
                            .font(.system(size: 60))
                            .foregroundColor(AppTheme.Colors.gold)
                        
                        Text("Daily Bread Premium")
                            .font(AppTheme.Typography.largeTitle)
                            .foregroundColor(.white)
                        
                        Text("Desbloqueie todo o potencial")
                            .font(AppTheme.Typography.callout)
                            .foregroundColor(.white.opacity(0.9))
                    }
                    .padding(.bottom, AppTheme.Spacing.lg)
                    
                    // Features
                    VStack(spacing: AppTheme.Spacing.md) {
                        FeatureRow(icon: "sparkles", title: "Sermões ilimitados com IA")
                        FeatureRow(icon: "book.closed", title: "Acesso completo à Bíblia")
                        FeatureRow(icon: "square.and.arrow.up", title: "Exportação em PDF profissional")
                        FeatureRow(icon: "message", title: "Chat com IA para refinamento")
                        FeatureRow(icon: "icloud", title: "Sincronização na nuvem")
                        FeatureRow(icon: "bell", title: "Sem anúncios")
                    }
                    .padding(.horizontal, AppTheme.Spacing.lg)
                    .padding(.bottom, AppTheme.Spacing.lg)
                    
                    // Subscription options
                    VStack(spacing: AppTheme.Spacing.md) {
                        ForEach(subscriptionService.offerings) { offering in
                            SubscriptionOptionCard(
                                offering: offering,
                                isSelected: selectedOffering?.id == offering.id
                            )
                            .onTapGesture {
                                selectedOffering = offering
                            }
                        }
                    }
                    .padding(.horizontal, AppTheme.Spacing.lg)
                    
                    // Subscribe button
                    Button(action: subscribeTapped) {
                        HStack {
                            if isPurchasing {
                                ProgressView()
                                    .progressViewStyle(CircularProgressViewStyle(tint: .white))
                            } else {
                                Text("Assinar Agora")
                                    .font(AppTheme.Typography.bodyBold)
                            }
                        }
                        .foregroundColor(AppTheme.Colors.teal)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(.white)
                        .cornerRadius(AppTheme.CornerRadius.md)
                    }
                    .disabled(selectedOffering == nil || isPurchasing)
                    .opacity(selectedOffering == nil ? 0.6 : 1.0)
                    .padding(.horizontal, AppTheme.Spacing.lg)
                    
                    // Restore purchases
                    Button("Restaurar Compras") {
                        restorePurchases()
                    }
                    .font(AppTheme.Typography.callout)
                    .foregroundColor(.white.opacity(0.8))
                    .padding(.bottom, AppTheme.Spacing.md)
                    
                    // Terms
                    Text("Renovação automática. Cancele a qualquer momento.")
                        .font(AppTheme.Typography.caption)
                        .foregroundColor(.white.opacity(0.7))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, AppTheme.Spacing.xl)
                        .padding(.bottom, AppTheme.Spacing.lg)
                }
            }
        }
        .alert("Erro", isPresented: $showError) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(errorMessage)
        }
        .onAppear {
            // Seleciona a oferta featured por padrão
            if selectedOffering == nil {
                selectedOffering = subscriptionService.offerings.first { $0.isFeatured } ?? subscriptionService.offerings.first
            }
        }
    }
    
    // MARK: - Actions
    
    private func subscribeTapped() {
        guard let offering = selectedOffering else { return }
        
        isPurchasing = true
        
        Task {
            do {
                try await subscriptionService.purchase(offering)
                dismiss()
            } catch {
                errorMessage = error.localizedDescription
                showError = true
            }
            isPurchasing = false
        }
    }
    
    private func restorePurchases() {
        isPurchasing = true
        
        Task {
            do {
                try await subscriptionService.restorePurchases()
                if subscriptionService.isSubscribed {
                    dismiss()
                } else {
                    errorMessage = "Nenhuma compra anterior encontrada"
                    showError = true
                }
            } catch {
                errorMessage = error.localizedDescription
                showError = true
            }
            isPurchasing = false
        }
    }
}

// MARK: - Supporting Views

struct FeatureRow: View {
    let icon: String
    let title: String
    
    var body: some View {
        HStack(spacing: AppTheme.Spacing.md) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundColor(AppTheme.Colors.gold)
                .frame(width: 30)
            
            Text(title)
                .font(AppTheme.Typography.body)
                .foregroundColor(.white)
            
            Spacer()
        }
    }
}

struct SubscriptionOptionCard: View {
    let offering: SubscriptionOffering
    let isSelected: Bool
    
    var body: some View {
        VStack(alignment: .leading, spacing: AppTheme.Spacing.sm) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(offering.title)
                        .font(AppTheme.Typography.bodyBold)
                        .foregroundColor(.white)
                    
                    Text(offering.description)
                        .font(AppTheme.Typography.caption)
                        .foregroundColor(.white.opacity(0.8))
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 4) {
                    Text(offering.price)
                        .font(AppTheme.Typography.title3)
                        .foregroundColor(.white)
                    
                    if let discount = offering.discount {
                        Text(discount)
                            .font(AppTheme.Typography.caption2)
                            .foregroundColor(AppTheme.Colors.gold)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 2)
                            .background(AppTheme.Colors.gold.opacity(0.2))
                            .cornerRadius(4)
                    }
                }
            }
        }
        .padding(AppTheme.Spacing.md)
        .background(
            RoundedRectangle(cornerRadius: AppTheme.CornerRadius.md)
                .stroke(isSelected ? Color.white : Color.white.opacity(0.3), lineWidth: 2)
                .background(
                    RoundedRectangle(cornerRadius: AppTheme.CornerRadius.md)
                        .fill(Color.white.opacity(isSelected ? 0.2 : 0.1))
                )
        )
        .overlay(
            offering.isFeatured ?
            VStack {
                Text("MAIS POPULAR")
                    .font(AppTheme.Typography.caption2)
                    .foregroundColor(AppTheme.Colors.teal)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 4)
                    .background(AppTheme.Colors.gold)
                    .cornerRadius(8)
                    .offset(y: -10)
                Spacer()
            } : nil
        )
    }
}

// MARK: - Preview

#Preview("Hard Paywall") {
    PaywallView(isHardPaywall: true)
}

#Preview("Soft Paywall") {
    PaywallView(isHardPaywall: false)
}
