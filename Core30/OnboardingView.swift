import SwiftUI

struct OnboardingView: View {
    @AppStorage("onboarded") private var onboarded = false
    @AppStorage("reminderOn") private var reminderOn = false
    @AppStorage("reminderTime") private var reminderTime: Double = 18 * 3600
    @AppStorage(Lang.storageKey) private var language = AppLanguage.system.rawValue
    @State private var page = 0

    var body: some View {
        VStack {
            Picker(L("Idioma", "Language"), selection: $language) {
                ForEach(AppLanguage.allCases) { Text($0.label).tag($0.rawValue) }
            }
            .pickerStyle(.segmented)
            .padding()

            TabView(selection: $page) {
                pageView(icon: "flame.fill",
                         title: L("Abdomen fuerte en 30 días", "Stronger abs in 30 days"),
                         text: L("Rutinas cortas en casa, sin equipo. Cada día sube un poquito la intensidad.",
                                 "Short home workouts, no equipment. The intensity goes up a little every day."))
                    .tag(0)
                pageView(icon: "hand.thumbsup.fill",
                         title: L("Sin anuncios y sin cuenta", "No ads, no account"),
                         text: L("El plan Principiante es gratis para siempre. Tu progreso se guarda en tu teléfono.",
                                 "The Beginner plan is free forever. Your progress stays on your phone."))
                    .tag(1)
                pageView(icon: "bell.badge.fill",
                         title: L("Te recordamos entrenar", "We'll remind you to train"),
                         text: L("Un aviso amable al día para no perder tu racha. Puedes cambiarlo cuando quieras.",
                                 "One friendly reminder a day to keep your streak. Change it anytime."))
                    .tag(2)
            }
            .tabViewStyle(.page(indexDisplayMode: .always))
            .indexViewStyle(.page(backgroundDisplayMode: .always))

            Text(L("Consulta a tu médico antes de empezar a hacer ejercicio.",
                   "Check with your doctor before starting to exercise."))
                .font(.caption2)
                .foregroundStyle(.secondary)

            Button {
                if page < 2 {
                    withAnimation { page += 1 }
                } else {
                    Task {
                        if await ReminderManager.requestPermission() {
                            reminderOn = true
                            ReminderManager.scheduleDaily(at: Calendar.current.startOfDay(for: Date()).addingTimeInterval(reminderTime))
                        }
                        onboarded = true
                    }
                }
            } label: {
                Text(page < 2 ? L("Siguiente", "Next") : L("Empezar", "Let's go"))
                    .font(.title3.bold())
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.orange, in: RoundedRectangle(cornerRadius: 16))
                    .foregroundStyle(.white)
            }
            .padding()
        }
    }

    private func pageView(icon: String, title: String, text: String) -> some View {
        VStack(spacing: 20) {
            Image(systemName: icon)
                .font(.system(size: 100))
                .foregroundStyle(.orange)
                .symbolEffect(.bounce, value: page)
            Text(title)
                .font(.largeTitle.bold())
                .multilineTextAlignment(.center)
            Text(text)
                .font(.title3)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding(30)
    }
}
