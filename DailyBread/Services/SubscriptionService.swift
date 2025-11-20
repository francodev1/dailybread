//
//  SubscriptionService.swift
//  Daily Bread
//
//  Created on November 20, 2025.
//

import Foundation
import Combine
import StoreKit

/// Serviço de gerenciamento de assinaturas via RevenueCat
///
/// Setup RevenueCat:
/// 1. Adicionar RevenueCat SDK via SPM: https://github.com/RevenueCat/purchases-ios
/// 2. Configurar produtos no App Store Connect
/// 3. Configurar no dashboard do RevenueCat
@MainActor
class SubscriptionService: ObservableObject {
    
    static let shared = SubscriptionService()
    
    // MARK: - Published Properties
    @Published var isSubscribed: Bool = false
    @Published var offerings: [SubscriptionOffering] = []
    @Published var isLoading: Bool = false
    
    // MARK: - Configuration
    private let revenueCatAPIKey = "" // TODO: Adicionar sua API Key
    
    // Product IDs (configurar no App Store Connect)
    private let monthlyProductID = "dailybread.monthly"
    private let yearlyProductID = "dailybread.yearly"
    
    private init() {
        // Mock para desenvolvimento
        setupMockOfferings()
    }
    
    // MARK: - Setup
    
    /// Configura o RevenueCat
    func configure() {
        /*
        // Implementação real com RevenueCat:
        Purchases.logLevel = .debug
        Purchases.configure(withAPIKey: revenueCatAPIKey)
        
        Task {
            await checkSubscriptionStatus()
            await fetchOfferings()
        }
        */
    }
    
    // MARK: - Subscription Status
    
    /// Verifica status da assinatura
    func checkSubscriptionStatus() async {
        isLoading = true
        defer { isLoading = false }
        
        // Mock
        await Task.sleep(1_000_000_000)
        isSubscribed = UserDefaults.standard.bool(forKey: "isSubscribed")
        
        /*
        // Implementação real:
        do {
            let customerInfo = try await Purchases.shared.customerInfo()
            isSubscribed = customerInfo.entitlements["premium"]?.isActive == true
        } catch {
            print("❌ Erro ao verificar assinatura: \(error)")
        }
        */
    }
    
    // MARK: - Offerings
    
    /// Busca ofertas disponíveis
    func fetchOfferings() async {
        isLoading = true
        defer { isLoading = false }
        
        // Mock
        setupMockOfferings()
        
        /*
        // Implementação real:
        do {
            let offerings = try await Purchases.shared.offerings()
            if let current = offerings.current {
                self.offerings = current.availablePackages.map { package in
                    SubscriptionOffering(
                        id: package.identifier,
                        title: package.storeProduct.localizedTitle,
                        description: package.storeProduct.localizedDescription,
                        price: package.storeProduct.localizedPriceString,
                        period: package.packageType == .monthly ? .monthly : .yearly
                    )
                }
            }
        } catch {
            print("❌ Erro ao buscar ofertas: \(error)")
        }
        */
    }
    
    // MARK: - Purchase
    
    /// Realiza compra de assinatura
    func purchase(_ offering: SubscriptionOffering) async throws {
        isLoading = true
        defer { isLoading = false }
        
        // Mock para desenvolvimento
        try await Task.sleep(nanoseconds: 2_000_000_000)
        UserDefaults.standard.set(true, forKey: "isSubscribed")
        isSubscribed = true
        
        /*
        // Implementação real:
        do {
            let package = ... // Buscar package correspondente
            let result = try await Purchases.shared.purchase(package: package)
            
            if result.customerInfo.entitlements["premium"]?.isActive == true {
                isSubscribed = true
            }
        } catch {
            throw SubscriptionError.purchaseFailed
        }
        */
    }
    
    // MARK: - Restore
    
    /// Restaura compras anteriores
    func restorePurchases() async throws {
        isLoading = true
        defer { isLoading = false }
        
        // Mock
        try await Task.sleep(nanoseconds: 1_000_000_000)
        
        /*
        // Implementação real:
        do {
            let customerInfo = try await Purchases.shared.restorePurchases()
            isSubscribed = customerInfo.entitlements["premium"]?.isActive == true
        } catch {
            throw SubscriptionError.restoreFailed
        }
        */
    }
    
    // MARK: - Mock Setup
    
    private func setupMockOfferings() {
        offerings = [
            SubscriptionOffering(
                id: "monthly",
                title: "Mensal",
                description: "Acesso completo por um mês",
                price: "R$ 19,90",
                period: .monthly
            ),
            SubscriptionOffering(
                id: "yearly",
                title: "Anual",
                description: "Acesso completo por um ano",
                price: "R$ 149,90",
                period: .yearly,
                isFeatured: true,
                discount: "Economize 37%"
            )
        ]
    }
}

// MARK: - Models

struct SubscriptionOffering: Identifiable {
    let id: String
    let title: String
    let description: String
    let price: String
    let period: Period
    var isFeatured: Bool = false
    var discount: String?
    
    enum Period {
        case monthly
        case yearly
        
        var displayName: String {
            switch self {
            case .monthly: return "Mensal"
            case .yearly: return "Anual"
            }
        }
    }
}

// MARK: - Errors

enum SubscriptionError: LocalizedError {
    case purchaseFailed
    case restoreFailed
    case notConfigured
    
    var errorDescription: String? {
        switch self {
        case .purchaseFailed:
            return "Não foi possível completar a compra"
        case .restoreFailed:
            return "Não foi possível restaurar as compras"
        case .notConfigured:
            return "Serviço de assinatura não configurado"
        }
    }
}
