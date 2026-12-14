import Foundation
import StoreKit

/// Maneja la suscripción Pro de $4.99 al mes con StoreKit 2.
@MainActor
final class StoreManager: ObservableObject {
    /// Debe ser IGUAL al ID que crees en App Store Connect.
    static let monthlyID = "com.hrc.core365.pro.monthly"

    @Published private(set) var product: Product?
    @Published private(set) var isPro = false
    @Published private(set) var trialEligible = false
    @Published private(set) var isBusy = false
    @Published var errorMessage: String?

    private var updatesTask: Task<Void, Never>?

    init() {
        updatesTask = Task { [weak self] in
            for await result in Transaction.updates {
                if case .verified(let transaction) = result {
                    await transaction.finish()
                }
                await self?.refreshEntitlements()
            }
        }
        Task { await load() }
    }

    /// Texto del precio, ej. "$4.99".
    var priceText: String { product?.displayPrice ?? "$4.99" }

    /// Días de prueba gratis (si configuraste una en App Store Connect y el usuario puede usarla).
    var freeTrialDays: Int? {
        guard trialEligible,
              let offer = product?.subscription?.introductoryOffer,
              offer.paymentMode == .freeTrial else { return nil }
        return offer.period.approxDays
    }

    func load() async {
        do {
            let products = try await Product.products(for: [Self.monthlyID])
            product = products.first
            if let sub = product?.subscription {
                trialEligible = await sub.isEligibleForIntroOffer
            }
        } catch {
            errorMessage = L("No se pudo cargar el precio. Revisa tu conexión a internet.", "Couldn't load the price. Check your internet connection.")
        }
        await refreshEntitlements()
    }

    func refreshEntitlements() async {
        var active = false
        for await result in Transaction.currentEntitlements {
            if case .verified(let t) = result,
               t.productID == Self.monthlyID,
               t.revocationDate == nil {
                active = true
            }
        }
        isPro = active
    }

    func purchase() async {
        if product == nil { await load() }
        guard let product else {
            errorMessage = L("La suscripción no está disponible ahora. Intenta más tarde.", "The subscription isn't available right now. Try again later.")
            return
        }
        let trialDays = freeTrialDays
        isBusy = true
        defer { isBusy = false }
        do {
            let result = try await product.purchase()
            switch result {
            case .success(let verification):
                if case .verified(let transaction) = verification {
                    await transaction.finish()
                    await refreshEntitlements()
                    if let days = trialDays {
                        // Avisamos un día antes del primer cobro.
                        ReminderManager.scheduleTrialEndingReminder(
                            purchaseDate: transaction.purchaseDate,
                            trialDays: days,
                            price: product.displayPrice)
                    }
                    trialEligible = false
                } else {
                    errorMessage = L("No pudimos verificar la compra.", "We couldn't verify the purchase.")
                }
            case .userCancelled, .pending:
                break
            @unknown default:
                break
            }
        } catch {
            errorMessage = L("La compra no se completó. Intenta de nuevo.", "The purchase didn't go through. Please try again.")
        }
    }

    func restore() async {
        isBusy = true
        defer { isBusy = false }
        do {
            try await AppStore.sync()
            await refreshEntitlements()
            if !isPro { errorMessage = L("No encontramos una suscripción activa en esta cuenta de Apple.", "No active subscription found for this Apple Account.") }
        } catch {
            errorMessage = L("No se pudieron restaurar las compras.", "Couldn't restore purchases.")
        }
    }
}

extension Product.SubscriptionPeriod {
    var approxDays: Int {
        switch unit {
        case .day: return value
        case .week: return value * 7
        case .month: return value * 30
        case .year: return value * 365
        @unknown default: return value
        }
    }
}
