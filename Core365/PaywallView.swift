import SwiftUI

enum Links {
    // Cambia esta dirección por la de tu política de privacidad publicada.
    static let privacy = URL(string: "https://github.com/vealino50/Core365/blob/main/PRIVACY.md")!
    static let terms = URL(string: "https://www.apple.com/legal/internet-services/itunes/dev/stdeula/")!
}

/// Pantalla de pago clara: precio visible ANTES de la prueba, sin cobros por sorpresa.
struct PaywallView: View {
    @EnvironmentObject private var store: StoreManager
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 22) {
                    Image(systemName: "crown.fill")
                        .font(.system(size: 64))
                        .foregroundStyle(.orange)
                        .symbolEffect(.bounce, value: store.isPro)
                        .padding(.top)

                    Text("Core365 Pro").font(.largeTitle.bold())

                    if store.isPro {
                        Text(L("¡Ya eres Pro! Gracias por apoyar la app. 🙌", "You're Pro! Thanks for supporting the app. 🙌"))
                            .font(.headline)
                            .multilineTextAlignment(.center)
                    }

                    VStack(alignment: .leading, spacing: 14) {
                        benefit("figure.strengthtraining.functional",
                                L("Planes Intermedio y Avanzado de 30 días", "Intermediate and Advanced 30-day plans"))
                        benefit("chart.line.uptrend.xyaxis",
                                L("Más ejercicios y más intensidad cada día", "More exercises and more intensity every day"))
                        benefit("nosign",
                                L("Sin anuncios, nunca", "No ads, ever"))
                        benefit("heart.fill",
                                L("El plan Principiante sigue gratis para siempre", "The Beginner plan stays free forever"))
                    }
                    .padding()
                    .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 20))

                    if !store.isPro {
                        priceBox
                        buyButton
                    }

                    Button(L("Restaurar compras", "Restore purchases")) {
                        Task { await store.restore() }
                    }
                    .font(.callout)

                    Text(L("La suscripción se renueva cada mes automáticamente hasta que la canceles. Puedes cancelar cuando quieras en Ajustes > tu nombre > Suscripciones, al menos 24 horas antes de la renovación.",
                           "The subscription renews automatically every month until you cancel. You can cancel anytime in Settings > your name > Subscriptions, at least 24 hours before renewal."))
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)

                    HStack(spacing: 20) {
                        Link(L("Privacidad", "Privacy"), destination: Links.privacy)
                        Link(L("Términos de uso", "Terms of Use"), destination: Links.terms)
                    }
                    .font(.caption)
                }
                .padding()
            }
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(L("Cerrar", "Close")) { dismiss() }
                }
            }
            .alert(L("Aviso", "Notice"), isPresented: Binding(
                get: { store.errorMessage != nil },
                set: { if !$0 { store.errorMessage = nil } })) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(store.errorMessage ?? "")
            }
            .onChange(of: store.isPro) { _, isPro in
                if isPro { dismiss() }
            }
        }
    }

    private var priceBox: some View {
        VStack(spacing: 6) {
            if let days = store.freeTrialDays {
                Text(L("\(days) días gratis", "\(days) days free"))
                    .font(.title2.bold())
                Text(L("Después \(store.priceText) al mes. Te avisamos un día antes del primer cobro.",
                       "Then \(store.priceText)/month. We'll remind you one day before the first charge."))
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            } else {
                Text(L("\(store.priceText) al mes", "\(store.priceText)/month"))
                    .font(.title2.bold())
                Text(L("Cancela cuando quieras.", "Cancel anytime."))
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
        }
    }

    private var buyButton: some View {
        Button {
            Task { await store.purchase() }
        } label: {
            Group {
                if store.isBusy {
                    ProgressView().tint(.white)
                } else {
                    Text(store.freeTrialDays != nil
                         ? L("Empezar prueba gratis", "Start free trial")
                         : L("Suscribirme por \(store.priceText)/mes", "Subscribe for \(store.priceText)/month"))
                }
            }
            .font(.title3.bold())
            .frame(maxWidth: .infinity)
            .frame(height: 58)
            .background(Color.orange, in: RoundedRectangle(cornerRadius: 16))
            .foregroundStyle(.white)
        }
        .disabled(store.isBusy)
    }

    private func benefit(_ icon: String, _ text: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .foregroundStyle(.orange)
                .frame(width: 28)
            Text(text)
            Spacer()
        }
    }
}
