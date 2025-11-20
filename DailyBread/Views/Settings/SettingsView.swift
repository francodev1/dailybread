//
//  SettingsView.swift
//  Daily Bread
//
//  Created on November 20, 2025.
//

import SwiftUI

struct SettingsView: View {
    @StateObject private var subscriptionService = SubscriptionService.shared
    @State private var showPaywall = false
    
    var body: some View {
        NavigationStack {
            List {
                // Subscription Section
                Section {
                    if subscriptionService.isSubscribed {
                        HStack {
                            Image(systemName: "crown.fill")
                                .foregroundColor(AppTheme.Colors.gold)
                            Text("Daily Bread Premium")
                                .font(AppTheme.Typography.bodyBold)
                            Spacer()
                            Text("Ativo")
                                .font(AppTheme.Typography.caption)
                                .foregroundColor(AppTheme.Colors.accent)
                        }
                    } else {
                        Button(action: { showPaywall = true }) {
                            HStack {
                                Image(systemName: "crown")
                                    .foregroundColor(AppTheme.Colors.gold)
                                Text("Assinar Premium")
                                    .foregroundColor(AppTheme.Colors.textPrimary)
                                Spacer()
                                Image(systemName: "chevron.right")
                                    .font(.caption)
                                    .foregroundColor(AppTheme.Colors.textSecondary)
                            }
                        }
                    }
                } header: {
                    Text("Assinatura")
                }
                
                // App Settings
                Section {
                    NavigationLink(destination: Text("Em breve")) {
                        Label("Versão da Bíblia", systemImage: "book.closed")
                    }
                    
                    NavigationLink(destination: Text("Em breve")) {
                        Label("Aparência", systemImage: "paintbrush")
                    }
                    
                    NavigationLink(destination: Text("Em breve")) {
                        Label("Notificações", systemImage: "bell")
                    }
                } header: {
                    Text("Preferências")
                }
                
                // Support
                Section {
                    Link(destination: URL(string: "mailto:suporte@dailybread.app")!) {
                        Label("Suporte", systemImage: "questionmark.circle")
                    }
                    
                    Link(destination: URL(string: "https://dailybread.app/privacy")!) {
                        Label("Política de Privacidade", systemImage: "hand.raised")
                    }
                    
                    Link(destination: URL(string: "https://dailybread.app/terms")!) {
                        Label("Termos de Uso", systemImage: "doc.text")
                    }
                    
                    Button(action: shareApp) {
                        Label("Compartilhar App", systemImage: "square.and.arrow.up")
                    }
                } header: {
                    Text("Suporte")
                }
                
                // About
                Section {
                    HStack {
                        Text("Versão")
                        Spacer()
                        Text("1.0.0")
                            .foregroundColor(AppTheme.Colors.textSecondary)
                    }
                    
                    HStack {
                        Text("Build")
                        Spacer()
                        Text("1")
                            .foregroundColor(AppTheme.Colors.textSecondary)
                    }
                } header: {
                    Text("Sobre")
                }
            }
            .navigationTitle("Configurações")
            .sheet(isPresented: $showPaywall) {
                PaywallView(isHardPaywall: false)
            }
        }
    }
    
    private func shareApp() {
        let message = "Conheça o Daily Bread - O app perfeito para pastores e pregadores criarem sermões inspiradores!"
        let url = URL(string: "https://apps.apple.com/app/dailybread")!
        
        let activityVC = UIActivityViewController(activityItems: [message, url], applicationActivities: nil)
        
        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
           let window = windowScene.windows.first,
           let rootVC = window.rootViewController {
            rootVC.present(activityVC, animated: true)
        }
    }
}

#Preview {
    SettingsView()
}
