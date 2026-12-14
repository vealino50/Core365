import Foundation

struct SessionRecord: Codable, Identifiable {
    var id = UUID()
    let date: Date
    let level: Level
    let day: Int
    let seconds: Int
    let calories: Int
}

struct DayMinutes: Identifiable {
    let date: Date
    let minutes: Int
    var id: Date { date }
}

/// Guarda el progreso en el teléfono. No hace falta crear cuenta.
@MainActor
final class ProgressStore: ObservableObject {
    @Published private(set) var sessions: [SessionRecord] = []
    @Published private(set) var completed: [String: Set<Int>] = [:]

    private let key = "core365.progress.v1"

    private struct Saved: Codable {
        var sessions: [SessionRecord]
        var completed: [String: Set<Int>]
    }

    init() { load() }

    func isDone(_ day: Int, level: Level) -> Bool {
        completed[level.rawValue, default: []].contains(day)
    }

    func doneCount(_ level: Level) -> Int {
        completed[level.rawValue, default: []].count
    }

    func nextDay(for level: Level) -> Int {
        (1...30).first { !isDone($0, level: level) } ?? 30
    }

    func record(level: Level, day: Int, seconds: Int) {
        let kcal = Int(Double(seconds) / 60 * level.caloriesPerMinute)
        sessions.append(SessionRecord(date: Date(), level: level, day: day, seconds: seconds, calories: kcal))
        completed[level.rawValue, default: []].insert(day)
        save()
    }

    func markRest(level: Level, day: Int) {
        completed[level.rawValue, default: []].insert(day)
        save()
    }

    func reset(level: Level) {
        completed[level.rawValue] = []
        save()
    }

    func resetAll() {
        sessions = []
        completed = [:]
        save()
    }

    // MARK: Estadísticas

    var totalWorkouts: Int { sessions.count }
    var totalMinutes: Int { sessions.reduce(0) { $0 + $1.seconds } / 60 }
    var totalCalories: Int { sessions.reduce(0) { $0 + $1.calories } }

    /// Días seguidos entrenando (cuenta hoy o, si no has entrenado hoy, desde ayer).
    var streak: Int {
        let cal = Calendar.current
        let days = Set(sessions.map { cal.startOfDay(for: $0.date) })
        var cursor = cal.startOfDay(for: Date())
        if !days.contains(cursor) {
            guard let yesterday = cal.date(byAdding: .day, value: -1, to: cursor) else { return 0 }
            cursor = yesterday
        }
        var count = 0
        while days.contains(cursor) {
            count += 1
            guard let prev = cal.date(byAdding: .day, value: -1, to: cursor) else { break }
            cursor = prev
        }
        return count
    }

    /// Minutos entrenados en los últimos 7 días.
    var lastSevenDays: [DayMinutes] {
        let cal = Calendar.current
        let today = cal.startOfDay(for: Date())
        return (0..<7).reversed().compactMap { offset in
            guard let d = cal.date(byAdding: .day, value: -offset, to: today) else { return nil }
            let secs = sessions.filter { cal.isDate($0.date, inSameDayAs: d) }.reduce(0) { $0 + $1.seconds }
            return DayMinutes(date: d, minutes: Int((Double(secs) / 60).rounded(.up)))
        }
    }

    // MARK: Guardar / cargar

    private func load() {
        guard let data = UserDefaults.standard.data(forKey: key),
              let saved = try? JSONDecoder().decode(Saved.self, from: data) else { return }
        sessions = saved.sessions
        completed = saved.completed
    }

    private func save() {
        let saved = Saved(sessions: sessions, completed: completed)
        if let data = try? JSONEncoder().encode(saved) {
            UserDefaults.standard.set(data, forKey: key)
        }
    }
}
