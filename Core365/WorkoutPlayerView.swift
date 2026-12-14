import SwiftUI
import AVFoundation

/// Lee en voz alta los ejercicios (en español o inglés).
final class Speaker {
    static let shared = Speaker()
    private let synth = AVSpeechSynthesizer()

    func say(_ text: String) {
        guard UserDefaults.standard.object(forKey: "voiceOn") as? Bool ?? true else { return }
        try? AVAudioSession.sharedInstance().setCategory(.playback, options: [.duckOthers, .mixWithOthers])
        try? AVAudioSession.sharedInstance().setActive(true)
        synth.stopSpeaking(at: .immediate)
        let u = AVSpeechUtterance(string: text)
        u.voice = AVSpeechSynthesisVoice(language: Lang.speechCode)
        synth.speak(u)
    }

    func stop() { synth.stopSpeaking(at: .immediate) }
}

struct WorkoutPlayerView: View {
    let workout: WorkoutDay
    @EnvironmentObject private var progress: ProgressStore
    @Environment(\.dismiss) private var dismiss

    private enum Phase { case getReady, exercise, rest, finished }

    @State private var phase: Phase = .getReady
    @State private var index = 0
    @State private var remaining = 10
    @State private var paused = false
    @State private var elapsed = 0
    @State private var confirmQuit = false

    private let ticker = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    private var item: WorkoutItem { workout.items[index] }

    var body: some View {
        VStack(spacing: 24) {
            topBar
            if phase == .finished {
                finishedView
            } else {
                Spacer()
                exerciseView
                Spacer()
                controls
            }
        }
        .padding()
        .onAppear {
            UIApplication.shared.isIdleTimerDisabled = true
            Speaker.shared.say(L("Prepárate. Primer ejercicio: \(item.exercise.name)",
                                 "Get ready. First exercise: \(item.exercise.name)"))
        }
        .onDisappear {
            UIApplication.shared.isIdleTimerDisabled = false
            Speaker.shared.stop()
        }
        .onReceive(ticker) { _ in tick() }
        .alert(L("¿Salir del entrenamiento?", "Quit workout?"), isPresented: $confirmQuit) {
            Button(L("Salir", "Quit"), role: .destructive) { dismiss() }
            Button(L("Seguir entrenando", "Keep going"), role: .cancel) { paused = false }
        } message: {
            Text(L("Este día no se marcará como terminado.", "This day won't be marked as done."))
        }
    }

    // MARK: Vistas

    private var topBar: some View {
        HStack {
            Button {
                if phase == .finished { dismiss() } else { paused = true; confirmQuit = true }
            } label: {
                Image(systemName: "xmark").font(.title2.bold())
            }
            ProgressView(value: Double(phase == .finished ? workout.items.count : index),
                         total: Double(workout.items.count))
                .tint(.orange)
            Text("\(min(index + 1, workout.items.count))/\(workout.items.count)")
                .font(.caption.monospacedDigit())
        }
    }

    private var exerciseView: some View {
        VStack(spacing: 16) {
            Text(phaseTitle)
                .font(.headline)
                .foregroundStyle(phase == .exercise ? Color.orange : Color.secondary)
            Image(systemName: item.exercise.symbol)
                .font(.system(size: 140))
                .foregroundStyle(phase == .exercise ? Color.orange : Color.secondary)
                .symbolEffect(.pulse, isActive: phase == .exercise && !paused)
            Text(item.exercise.name)
                .font(.largeTitle.bold())
                .multilineTextAlignment(.center)
            if phase == .exercise && !item.exercise.timed {
                Text("x\(item.amount)")
                    .font(.system(size: 72, weight: .heavy, design: .rounded))
            } else {
                Text(timeText(remaining))
                    .font(.system(size: 72, weight: .heavy, design: .rounded).monospacedDigit())
            }
            if let tip = item.exercise.howTo.first, phase == .exercise {
                Text(tip)
                    .font(.callout)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }
        }
    }

    private var controls: some View {
        HStack(spacing: 16) {
            Button { paused.toggle() } label: {
                Image(systemName: paused ? "play.fill" : "pause.fill")
                    .font(.title2)
                    .frame(width: 64, height: 64)
                    .background(Color(.secondarySystemBackground), in: Circle())
            }
            Button { skip() } label: {
                Text(mainButtonTitle)
                    .font(.title3.bold())
                    .frame(maxWidth: .infinity)
                    .frame(height: 64)
                    .background(Color.orange, in: RoundedRectangle(cornerRadius: 20))
                    .foregroundStyle(.white)
            }
        }
    }

    private var finishedView: some View {
        VStack(spacing: 20) {
            Spacer()
            Image(systemName: "trophy.fill")
                .font(.system(size: 100))
                .foregroundStyle(.yellow)
                .symbolEffect(.bounce, value: phase == .finished)
            Text(L("¡Día \(workout.day) terminado!", "Day \(workout.day) complete!"))
                .font(.largeTitle.bold())
            HStack(spacing: 30) {
                result(timeText(elapsed), L("Tiempo", "Time"))
                result("\(Int(Double(elapsed) / 60 * workout.level.caloriesPerMinute))", "kcal")
                result("\(progress.streak)🔥", L("Racha", "Streak"))
            }
            Spacer()
            Button { dismiss() } label: {
                Text(L("Listo", "Done"))
                    .font(.title3.bold())
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.orange, in: RoundedRectangle(cornerRadius: 16))
                    .foregroundStyle(.white)
            }
        }
    }

    private func result(_ value: String, _ label: String) -> some View {
        VStack {
            Text(value).font(.title2.bold())
            Text(label).font(.caption).foregroundStyle(.secondary)
        }
    }

    private var phaseTitle: String {
        switch phase {
        case .getReady: return L("PREPÁRATE", "GET READY")
        case .rest: return L("DESCANSO · SIGUIENTE:", "REST · NEXT:")
        case .exercise: return item.exercise.isStretch ? L("ESTIRA", "STRETCH") : L("¡VAMOS!", "GO!")
        case .finished: return ""
        }
    }

    private var mainButtonTitle: String {
        switch phase {
        case .exercise: return item.exercise.timed ? L("Saltar", "Skip") : L("Hecho ✓", "Done ✓")
        default: return L("Empezar ya", "Start now")
        }
    }

    private func timeText(_ s: Int) -> String {
        String(format: "%d:%02d", s / 60, s % 60)
    }

    // MARK: Lógica

    private func tick() {
        guard !paused, phase != .finished else { return }
        elapsed += 1
        switch phase {
        case .getReady, .rest:
            remaining -= 1
            if (1...3).contains(remaining) { Speaker.shared.say("\(remaining)") }
            if remaining <= 0 { startExercise() }
        case .exercise:
            if item.exercise.timed {
                remaining -= 1
                if remaining == 3 { Speaker.shared.say(L("Tres segundos", "Three seconds")) }
                if remaining <= 0 { finishExercise() }
            }
        case .finished:
            break
        }
    }

    private func startExercise() {
        phase = .exercise
        remaining = item.exercise.timed ? item.amount : 0
        Speaker.shared.say("\(item.exercise.name), \(item.spokenAmount)")
    }

    private func finishExercise() {
        if index + 1 >= workout.items.count {
            complete()
            return
        }
        index += 1
        phase = .rest
        remaining = item.exercise.isStretch ? 5 : workout.level.restSeconds
        Speaker.shared.say(L("Descansa. Siguiente: \(item.exercise.name)",
                             "Rest. Next: \(item.exercise.name)"))
    }

    private func skip() {
        paused = false
        if phase == .exercise { finishExercise() } else { startExercise() }
    }

    private func complete() {
        phase = .finished
        progress.record(level: workout.level, day: workout.day, seconds: elapsed)
        UINotificationFeedbackGenerator().notificationOccurred(.success)
        Speaker.shared.say(L("¡Excelente! Terminaste el día \(workout.day).",
                             "Great job! You finished day \(workout.day)."))
    }
}
