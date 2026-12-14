import SwiftUI

struct WorkoutDetailView: View {
    let workout: WorkoutDay
    @EnvironmentObject private var progress: ProgressStore
    @Environment(\.dismiss) private var dismiss
    @State private var playing = false
    @State private var info: Exercise?

    var body: some View {
        Group {
            if workout.isRest {
                restDay
            } else {
                exerciseList
            }
        }
        .navigationTitle(L("Día \(workout.day)", "Day \(workout.day)"))
        .navigationBarTitleDisplayMode(.inline)
        .sheet(item: $info) { ex in ExerciseInfoView(exercise: ex) }
        .fullScreenCover(isPresented: $playing) {
            WorkoutPlayerView(workout: workout).environmentObject(progress)
        }
    }

    private var restDay: some View {
        VStack(spacing: 20) {
            Spacer()
            Text("🛌").font(.system(size: 80))
            Text(L("Día de descanso", "Rest day")).font(.largeTitle.bold())
            Text(L("Tus músculos crecen cuando descansan. Camina un poco, toma agua y duerme bien.",
                   "Your muscles grow while you rest. Take a walk, drink water and sleep well."))
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)
                .padding(.horizontal)
            Spacer()
            Button {
                progress.markRest(level: workout.level, day: workout.day)
                dismiss()
            } label: {
                Text(progress.isDone(workout.day, level: workout.level)
                     ? L("Listo ✓", "Done ✓")
                     : L("Marcar descanso como hecho", "Mark rest day as done"))
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.orange, in: RoundedRectangle(cornerRadius: 16))
                    .foregroundStyle(.white)
            }
            .padding()
        }
    }

    private var exerciseList: some View {
        VStack(spacing: 0) {
            List {
                Section {
                    HStack(spacing: 24) {
                        stat("\(workout.estimatedMinutes) min", L("Duración", "Duration"))
                        stat("\(workout.items.count)", L("Ejercicios", "Exercises"))
                        stat(workout.level.title, L("Nivel", "Level"))
                    }
                    .frame(maxWidth: .infinity)
                }
                Section(L("Toca un ejercicio para ver cómo se hace", "Tap an exercise to see how to do it")) {
                    ForEach(workout.items) { item in
                        Button { info = item.exercise } label: {
                            HStack(spacing: 14) {
                                Image(systemName: item.exercise.symbol)
                                    .font(.title2)
                                    .foregroundStyle(item.exercise.isStretch ? Color.teal : Color.orange)
                                    .frame(width: 40)
                                VStack(alignment: .leading) {
                                    Text(item.exercise.name).font(.body.bold())
                                    if item.exercise.isStretch {
                                        Text(L("Estiramiento", "Stretch")).font(.caption).foregroundStyle(.secondary)
                                    }
                                }
                                Spacer()
                                Text(item.amountText)
                                    .font(.headline.monospacedDigit())
                                    .foregroundStyle(.secondary)
                            }
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            Button { playing = true } label: {
                Label(L("Empezar", "Start"), systemImage: "play.fill")
                    .font(.title3.bold())
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.orange, in: RoundedRectangle(cornerRadius: 16))
                    .foregroundStyle(.white)
            }
            .padding()
        }
    }

    private func stat(_ value: String, _ label: String) -> some View {
        VStack {
            Text(value).font(.headline)
            Text(label).font(.caption).foregroundStyle(.secondary)
        }
    }
}

struct ExerciseInfoView: View {
    let exercise: Exercise
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 20) {
                Image(systemName: exercise.symbol)
                    .font(.system(size: 110))
                    .foregroundStyle(.orange)
                    .symbolEffect(.pulse)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical)
                ForEach(Array(exercise.howTo.enumerated()), id: \.offset) { i, step in
                    HStack(alignment: .top, spacing: 12) {
                        Text("\(i + 1)")
                            .font(.headline)
                            .frame(width: 30, height: 30)
                            .background(Color.orange.opacity(0.2), in: Circle())
                        Text(step).font(.body)
                    }
                }
                Spacer()
            }
            .padding()
            .navigationTitle(exercise.name)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button(L("Cerrar", "Close")) { dismiss() }
                }
            }
        }
        .presentationDetents([.medium, .large])
    }
}
