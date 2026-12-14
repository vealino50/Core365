import SwiftUI
import StoreKit

struct SettingsView: View {
    @EnvironmentObject private var store: StoreManager
    @EnvironmentObject private var progress: ProgressStore
    @AppStorage("reminderOn") private var reminderOn = false
    @AppStorage("reminderTime") private var reminderTime: Double = 18 * 3600 // 6:00 p. m.
    @AppStorage("voiceOn") private var voiceOn = true
    @AppStorage(Lang.storageKey) private var language = AppLanguage.system.rawValue

    @State private var showPaywall = false
    @State private var manageSubs = false
    @State private var confirmReset = false

    private var timeBinding: Binding<Date> {
        Binding(
            get: { Calendar.current.startOfDay(for: Date()).addingTimeInterval(reminderTime) },
            set: { newValue in
                reminderTime = newValue.timeIntervalSince(Calendar.current.startOfDay(for: newValue))
                if reminderOn { ReminderManager.scheduleDaily(at: newValue) }
            })
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Core365 Pro") {
                    HStack {
                        Text(L("Estado", "Status"))
                        Spacer()
                        Text(store.isPro ? "Pro ✓" : L("Gratis", "Free"))
                            .foregroundStyle(store.isPro ? Color.orange : Color.secondary)
                    }
                    if store.isPro {
                        Button(L("Administrar o cancelar suscripción", "Manage or cancel subscription")) {
                            manageSubs = true
                        }
                    } else {
                        Button(L("Ver Core365 Pro", "See Core365 Pro")) { showPaywall = true }
                    }
                    Button(L("Restaurar compras", "Restore purchases")) {
                        Task { await store.restore() }
                    }
                }

                Section(L("Recordatorios", "Reminders")) {
                    Toggle(L("Recordatorio diario", "Daily reminder"), isOn: $reminderOn)
                        .onChange(of: reminderOn) { _, on in
                            Task {
                                if on {
                                    if await ReminderManager.requestPermission() {
                                        ReminderManager.scheduleDaily(at: timeBinding.wrappedValue)
                                    } else {
                                        reminderOn = false
                                    }
                                } else {
                                    ReminderManager.cancelDaily()
                                }
                            }
                        }
                    if reminderOn {
                        DatePicker(L("Hora", "Time"), selection: timeBinding, displayedComponents: .hourAndMinute)
                    }
                }

                Section(L("Entrenamiento", "Workout")) {
                    Toggle(L("Voz que te guía", "Voice coach"), isOn: $voiceOn)
                    Picker(L("Idioma", "Language"), selection: $language) {
                        ForEach(AppLanguage.allCases) { lang in
                            Text(lang.label).tag(lang.rawValue)
                        }
                    }
                }

                Section(L("Progreso", "Progress")) {
                    Button(L("Borrar todo mi progreso", "Erase all my progress"), role: .destructive) {
                        confirmReset = true
                    }
                }

                Section {
                    Link(L("Política de privacidad", "Privacy Policy"), destination: Links.privacy)
                    Link(L("Términos de uso", "Terms of Use"), destination: Links.terms)
                    Text(L("Consulta a tu médico antes de empezar cualquier programa de ejercicio. Si sientes dolor o mareo, detente.",
                           "Check with your doctor before starting any exercise program. Stop if you feel pain or dizziness."))
                        .font(.caption)
                        .foregroundStyle(.secondary)
                } footer: {
                    Text("Core365 · HRC")
                }
            }
            .navigationTitle(L("Ajustes", "Settings"))
            .sheet(isPresented: $showPaywall) { PaywallView().environmentObject(store) }
            .manageSubscriptionsSheet(isPresented: $manageSubs)
            .confirmationDialog(L("¿Borrar todo tu progreso?", "Erase all your progress?"),
                                isPresented: $confirmReset, titleVisibility: .visible) {
                Button(L("Borrar", "Erase"), role: .destructive) { progress.resetAll() }
            } message: {
                Text(L("Esto no se puede deshacer.", "This can't be undone."))
            }
        }
    }
}
