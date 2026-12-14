import SwiftUI

struct HomeView: View {
    @EnvironmentObject private var store: StoreManager
    @EnvironmentObject private var progress: ProgressStore
    @AppStorage("level") private var levelRaw = Level.principiante.rawValue
    @State private var selected: DayRef?
    @State private var showPaywall = false

    private var level: Level { Level(rawValue: levelRaw) ?? .principiante }
    private var locked: Bool { level.isPro && !store.isPro }
    private let columns = Array(repeating: GridItem(.flexible(), spacing: 10), count: 5)

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    streakCard
                    levelPicker
                    startButton
                    dayGrid
                }
                .padding()
            }
            .navigationTitle("Core365")
            .navigationDestination(item: $selected) { ref in
                WorkoutDetailView(workout: WorkoutPlanner.day(ref.day, level: ref.level))
            }
            .sheet(isPresented: $showPaywall) { PaywallView().environmentObject(store) }
        }
    }

    // MARK: Partes

    private var streakCard: some View {
        HStack(spacing: 16) {
            Image(systemName: "flame.fill")
                .font(.system(size: 40))
                .foregroundStyle(.orange)
                .symbolEffect(.bounce, value: progress.streak)
            VStack(alignment: .leading, spacing: 4) {
                Text(L("Racha: \(progress.streak) días", "Streak: \(progress.streak) days"))
                    .font(.title3.bold())
                Text(progress.streak == 0
                     ? L("Entrena hoy para empezar tu racha.", "Work out today to start your streak.")
                     : L("¡Sigue así! Vuelve mañana.", "Keep it up! Come back tomorrow."))
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            Spacer()
        }
        .padding()
        .background(.orange.opacity(0.12), in: RoundedRectangle(cornerRadius: 20))
    }

    private var levelPicker: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(L("Elige tu nivel", "Choose your level")).font(.headline)
            ForEach(Level.allCases) { lvl in
                Button {
                    levelRaw = lvl.rawValue
                } label: {
                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(lvl.title).font(.body.bold())
                            Text(lvl.subtitle).font(.caption).foregroundStyle(.secondary)
                        }
                        Spacer()
                        if lvl.isPro && !store.isPro {
                            Image(systemName: "lock.fill").foregroundStyle(.secondary)
                        }
                        Text("\(progress.doneCount(lvl))/30")
                            .font(.caption.monospacedDigit())
                            .foregroundStyle(.secondary)
                        Image(systemName: lvl == level ? "checkmark.circle.fill" : "circle")
                            .foregroundStyle(lvl == level ? Color.orange : Color.secondary)
                    }
                    .padding()
                    .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 16))
                }
                .buttonStyle(.plain)
            }
        }
    }

    private var startButton: some View {
        let next = progress.nextDay(for: level)
        return Button {
            open(day: next)
        } label: {
            HStack {
                Image(systemName: locked ? "lock.fill" : "play.fill")
                Text(locked
                     ? L("Desbloquear \(level.title)", "Unlock \(level.title)")
                     : L("Empezar día \(next)", "Start day \(next)"))
            }
            .font(.title3.bold())
            .frame(maxWidth: .infinity)
            .padding()
            .background(Color.orange, in: RoundedRectangle(cornerRadius: 16))
            .foregroundStyle(.white)
        }
    }

    private var dayGrid: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(L("Plan de 30 días", "30-day plan")).font(.headline)
            LazyVGrid(columns: columns, spacing: 10) {
                ForEach(1...30, id: \.self) { day in
                    Button { open(day: day) } label: { dayCell(day) }
                        .buttonStyle(.plain)
                }
            }
            Text(L("🛌 = día de descanso. Tu progreso se guarda en tu teléfono, sin crear cuenta.",
                   "🛌 = rest day. Your progress is saved on your phone, no account needed."))
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }

    private func dayCell(_ day: Int) -> some View {
        let done = progress.isDone(day, level: level)
        let rest = WorkoutPlanner.restDays.contains(day)
        return ZStack {
            Circle()
                .fill(done ? Color.orange : Color(.secondarySystemBackground))
            if done {
                Image(systemName: "checkmark").font(.headline).foregroundStyle(.white)
            } else if rest {
                Text("🛌")
            } else {
                Text("\(day)").font(.headline.monospacedDigit())
            }
        }
        .frame(height: 54)
        .overlay {
            if day == progress.nextDay(for: level) && !done {
                Circle().stroke(Color.orange, lineWidth: 2.5)
            }
        }
    }

    private func open(day: Int) {
        if locked {
            showPaywall = true
        } else {
            selected = DayRef(day: day, level: level)
        }
    }
}
