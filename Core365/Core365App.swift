import SwiftUI

@main
struct Core365App: App {
    @StateObject private var store = StoreManager()
    @StateObject private var progress = ProgressStore()
    @AppStorage("onboarded") private var onboarded = false
    @AppStorage(Lang.storageKey) private var language = AppLanguage.system.rawValue

    var body: some Scene {
        WindowGroup {
            Group {
                if onboarded {
                    RootView()
                } else {
                    OnboardingView()
                }
            }
            .id(language) // Redibuja todo al cambiar de idioma
            .environmentObject(store)
            .environmentObject(progress)
            .tint(.orange)
        }
    }
}

struct RootView: View {
    var body: some View {
        TabView {
            HomeView()
                .tabItem { Label(L("Entrenar", "Train"), systemImage: "flame.fill") }
            StatsView()
                .tabItem { Label(L("Progreso", "Progress"), systemImage: "chart.bar.fill") }
            SettingsView()
                .tabItem { Label(L("Ajustes", "Settings"), systemImage: "gearshape.fill") }
        }
    }
}
