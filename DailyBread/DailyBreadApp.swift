//
//  DailyBreadApp.swift
//  DailyBread
//
//  Created by Lucas Franco on 20/11/25.
//

import SwiftUI
import Combine

@main
struct DailyBreadApp: App {
    @StateObject private var persistenceService = PersistenceService.shared
    @StateObject private var subscriptionService = SubscriptionService.shared
    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding = false
    
    init() {
        // Configurar tema e serviços
        configureAppearance()
    }
    
    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(persistenceService)
                .environmentObject(subscriptionService)
                .preferredColorScheme(nil) // ✅ Automático (segue preferência do sistema)
                .onAppear {
                    subscriptionService.configure()
                }
        }
    }
    
    private func configureAppearance() {
        // Configurar NavigationBar
        let appearance = UINavigationBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = UIColor(AppTheme.Colors.background)
        appearance.titleTextAttributes = [.foregroundColor: UIColor(AppTheme.Colors.textPrimary)]
        appearance.largeTitleTextAttributes = [.foregroundColor: UIColor(AppTheme.Colors.textPrimary)]
        
        UINavigationBar.appearance().standardAppearance = appearance
        UINavigationBar.appearance().scrollEdgeAppearance = appearance
        
        // Configurar TabBar
        let tabBarAppearance = UITabBarAppearance()
        tabBarAppearance.configureWithOpaqueBackground()
        tabBarAppearance.backgroundColor = UIColor(AppTheme.Colors.background)
        
        UITabBar.appearance().standardAppearance = tabBarAppearance
        UITabBar.appearance().scrollEdgeAppearance = tabBarAppearance
    }
}

// MARK: - Root View

struct RootView: View {
    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding = false
    @EnvironmentObject var subscriptionService: SubscriptionService
    @State private var showPaywall = false
    
    var body: some View {
        Group {
            if !hasCompletedOnboarding {
                OnboardingView()
                    .transition(.opacity)
            } else if !subscriptionService.isSubscribed && showPaywall {
                PaywallView(isHardPaywall: false)
                    .transition(.move(edge: .bottom))
            } else {
                MainTabView()
            }
        }
        .onChange(of: hasCompletedOnboarding) { newValue in
            if newValue && !subscriptionService.isSubscribed {
                withAnimation {
                    showPaywall = true
                }
            }
        }
        .onChange(of: subscriptionService.isSubscribed) { isSubscribed in
            if isSubscribed {
                withAnimation {
                    showPaywall = false
                }
            }
        }
    }
}

// MARK: - Main Tab View

struct MainTabView: View {
    @State private var showSermonCreation = false
    
    var body: some View {
        ZStack {
            TabView {
                SermonListView()
                    .tabItem {
                        Label("Sermões", systemImage: "doc.text.fill")
                    }
                
                SettingsView()
                    .tabItem {
                        Label("Configurações", systemImage: "gearshape.fill")
                    }
            }
            .accentColor(AppTheme.Colors.primary)
            
            // ✅ FAB (Floating Action Button) para novo sermão
            VStack {
                HStack {
                    Spacer()
                    Button(action: { showSermonCreation = true }) {
                        Image(systemName: "plus")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(.white)
                            .frame(width: 56, height: 56)
                            .background(AppTheme.Colors.primary)
                            .clipShape(Circle())
                            .shadow(color: AppTheme.Colors.primary.opacity(0.4), radius: 8, x: 0, y: 4)
                    }
                    .padding()
                }
                Spacer()
            }
        }
        .sheet(isPresented: $showSermonCreation) {
            SermonCreationView()
        }
    }
}
