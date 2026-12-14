import SwiftUI
import Charts

struct StatsView: View {
    @EnvironmentObject private var progress: ProgressStore

    var body: some View {
        NavigationStack {
            List {
                Section {
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 16) {
                        tile("🔥", "\(progress.streak)", L("Días seguidos", "Day streak"))
                        tile("✅", "\(progress.totalWorkouts)", L("Entrenamientos", "Workouts"))
                        tile("⏱️", "\(progress.totalMinutes)", L("Minutos", "Minutes"))
                        tile("⚡️", "\(progress.totalCalories)", L("Calorías (aprox.)", "Calories (est.)"))
                    }
                    .padding(.vertical, 6)
                }

                Section(L("Últimos 7 días (minutos)", "Last 7 days (minutes)")) {
                    Chart(progress.lastSevenDays) { entry in
                        BarMark(
                            x: .value(L("Día", "Day"), entry.date, unit: .day),
                            y: .value(L("Minutos", "Minutes"), entry.minutes)
                        )
                        .foregroundStyle(Color.orange)
                        .cornerRadius(6)
                    }
                    .chartXAxis {
                        AxisMarks(values: .stride(by: .day)) { _ in
                            AxisValueLabel(format: .dateTime.weekday(.narrow))
                        }
                    }
                    .frame(height: 180)
                    .padding(.vertical, 8)
                }

                Section(L("Historial", "History")) {
                    if progress.sessions.isEmpty {
                        Text(L("Aún no hay entrenamientos. ¡Hoy es un buen día para empezar!",
                               "No workouts yet. Today is a great day to start!"))
                            .foregroundStyle(.secondary)
                    }
                    ForEach(progress.sessions.reversed()) { s in
                        HStack {
                            VStack(alignment: .leading) {
                                Text("\(s.level.title) · \(L("Día", "Day")) \(s.day)").font(.body.bold())
                                Text(s.date.formatted(date: .abbreviated, time: .shortened))
                                    .font(.caption).foregroundStyle(.secondary)
                            }
                            Spacer()
                            Text("\(max(1, s.seconds / 60)) min · \(s.calories) kcal")
                                .font(.caption.monospacedDigit())
                                .foregroundStyle(.secondary)
                        }
                    }
                }
            }
            .navigationTitle(L("Progreso", "Progress"))
        }
    }

    private func tile(_ icon: String, _ value: String, _ label: String) -> some View {
        VStack(spacing: 4) {
            Text(icon).font(.title)
            Text(value).font(.title.bold().monospacedDigit())
            Text(label).font(.caption).foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 10)
        .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 16))
    }
}
