import Foundation

// MARK: - Niveles

enum Level: String, CaseIterable, Identifiable, Codable {
    case principiante, intermedio, avanzado

    var id: String { rawValue }

    var title: String {
        switch self {
        case .principiante: return L("Principiante", "Beginner")
        case .intermedio: return L("Intermedio", "Intermediate")
        case .avanzado: return L("Avanzado", "Advanced")
        }
    }

    var subtitle: String {
        switch self {
        case .principiante: return L("Gratis para siempre · 5–10 min al día", "Free forever · 5–10 min a day")
        case .intermedio: return L("Pro · 10–15 min al día", "Pro · 10–15 min a day")
        case .avanzado: return L("Pro · 15–20 min al día", "Pro · 15–20 min a day")
        }
    }

    /// Solo el nivel Principiante es gratis. Los demás son Pro.
    var isPro: Bool { self != .principiante }

    var index: Int {
        switch self {
        case .principiante: return 0
        case .intermedio: return 1
        case .avanzado: return 2
        }
    }

    var multiplier: Double {
        switch self {
        case .principiante: return 1.0
        case .intermedio: return 1.4
        case .avanzado: return 1.8
        }
    }

    var restSeconds: Int {
        switch self {
        case .principiante: return 25
        case .intermedio: return 20
        case .avanzado: return 15
        }
    }

    var caloriesPerMinute: Double {
        switch self {
        case .principiante: return 5
        case .intermedio: return 7
        case .avanzado: return 9
        }
    }
}

// MARK: - Ejercicios

struct Exercise: Identifiable, Hashable {
    let id: String
    let nameES: String
    let nameEN: String
    let symbol: String          // Símbolo animado (SF Symbols)
    let howToES: [String]
    let howToEN: [String]
    let timed: Bool             // true = segundos, false = repeticiones
    let base: Int               // Segundos o repeticiones el día 1
    var isStretch: Bool = false

    var name: String { Lang.isSpanish ? nameES : nameEN }
    var howTo: [String] { Lang.isSpanish ? howToES : howToEN }
}

struct WorkoutItem: Identifiable, Hashable {
    let id: Int
    let exercise: Exercise
    let amount: Int

    var amountText: String {
        exercise.timed ? "\(amount) s" : "x\(amount)"
    }

    var spokenAmount: String {
        exercise.timed ? L("\(amount) segundos", "\(amount) seconds") : L("\(amount) repeticiones", "\(amount) reps")
    }
}

struct WorkoutDay: Hashable {
    let day: Int
    let level: Level
    let isRest: Bool
    let items: [WorkoutItem]

    /// Minutos aproximados (cuenta ~3 s por repetición y los descansos).
    var estimatedMinutes: Int {
        guard !isRest else { return 0 }
        let work = items.reduce(0) { $0 + ($1.exercise.timed ? $1.amount : $1.amount * 3) }
        let rest = max(0, items.count - 1) * level.restSeconds
        return max(1, Int((Double(work + rest + 10) / 60).rounded()))
    }
}

struct DayRef: Hashable {
    let day: Int
    let level: Level
}

// MARK: - Biblioteca

enum ExerciseLibrary {
    static let core: [Exercise] = [
        Exercise(id: "crunch", nameES: "Abdominales", nameEN: "Crunches", symbol: "figure.core.training",
                 howToES: ["Acuéstate boca arriba con las rodillas dobladas.",
                         "Sube los hombros del piso usando el abdomen, no el cuello.",
                         "Baja despacio y repite."],
                 howToEN: ["Lie on your back with knees bent.",
                         "Lift your shoulders using your abs, not your neck.",
                         "Lower slowly and repeat."],
                 timed: false, base: 12),
        Exercise(id: "plank", nameES: "Plancha", nameEN: "Plank", symbol: "figure.strengthtraining.functional",
                 howToES: ["Apoya antebrazos y puntas de los pies.",
                         "Mantén el cuerpo recto, como una tabla.",
                         "Aprieta el abdomen y respira normal."],
                 howToEN: ["Rest on your forearms and toes.",
                         "Keep your body straight like a board.",
                         "Squeeze your abs and breathe normally."],
                 timed: true, base: 20),
        Exercise(id: "legraise", nameES: "Elevación de piernas", nameEN: "Leg Raises", symbol: "figure.pilates",
                 howToES: ["Acuéstate boca arriba con las piernas rectas.",
                         "Sube las piernas hasta formar una L.",
                         "Bájalas despacio sin tocar el piso."],
                 howToEN: ["Lie on your back with straight legs.",
                         "Raise your legs until they form an L.",
                         "Lower slowly without touching the floor."],
                 timed: false, base: 10),
        Exercise(id: "climbers", nameES: "Escaladores", nameEN: "Mountain Climbers", symbol: "figure.highintensity.intervaltraining",
                 howToES: ["Ponte en posición de lagartija con brazos rectos.",
                         "Lleva una rodilla al pecho y luego la otra, rápido.",
                         "Mantén la cadera baja."],
                 howToEN: ["Get into a push-up position with straight arms.",
                         "Drive one knee to your chest, then the other, fast.",
                         "Keep your hips low."],
                 timed: true, base: 20),
        Exercise(id: "russian", nameES: "Giro ruso", nameEN: "Russian Twists", symbol: "figure.cross.training",
                 howToES: ["Siéntate con las rodillas dobladas y el torso un poco atrás.",
                         "Gira el tronco a un lado y al otro.",
                         "Para más difícil, sube los pies del piso."],
                 howToEN: ["Sit with knees bent and lean back a little.",
                         "Twist your torso side to side.",
                         "For more challenge, lift your feet."],
                 timed: false, base: 14),
        Exercise(id: "bicycle", nameES: "Bicicleta", nameEN: "Bicycle Crunches", symbol: "figure.outdoor.cycle",
                 howToES: ["Acuéstate con las manos detrás de la cabeza.",
                         "Lleva el codo hacia la rodilla contraria.",
                         "Cambia de lado como si pedalearas."],
                 howToEN: ["Lie down with hands behind your head.",
                         "Bring one elbow toward the opposite knee.",
                         "Switch sides like pedaling a bike."],
                 timed: false, base: 14),
        Exercise(id: "heeltouch", nameES: "Toques de talón", nameEN: "Heel Touches", symbol: "figure.flexibility",
                 howToES: ["Acuéstate con las rodillas dobladas.",
                         "Sube un poco los hombros.",
                         "Toca un talón y luego el otro moviendo la cintura."],
                 howToEN: ["Lie down with knees bent.",
                         "Lift your shoulders slightly.",
                         "Reach for one heel, then the other."],
                 timed: false, base: 16),
        Exercise(id: "sideplank", nameES: "Plancha lateral", nameEN: "Side Plank", symbol: "figure.mind.and.body",
                 howToES: ["Apóyate en un antebrazo, de lado.",
                         "Sube la cadera y mantén el cuerpo recto.",
                         "Haz la mitad del tiempo de cada lado."],
                 howToEN: ["Lie on your side on one forearm.",
                         "Lift your hips and keep your body straight.",
                         "Do half the time on each side."],
                 timed: true, base: 20),
        Exercise(id: "flutter", nameES: "Patadas tijera", nameEN: "Flutter Kicks", symbol: "figure.rolling",
                 howToES: ["Acuéstate boca arriba con las piernas rectas.",
                         "Sube los pies un poco del piso.",
                         "Mueve las piernas arriba y abajo, alternando."],
                 howToEN: ["Lie on your back with straight legs.",
                         "Lift your feet slightly off the floor.",
                         "Kick your legs up and down, alternating."],
                 timed: true, base: 20),
        Exercise(id: "vup", nameES: "Abdominal en V", nameEN: "V-Ups", symbol: "figure.gymnastics",
                 howToES: ["Acuéstate con brazos y piernas estirados.",
                         "Sube brazos y piernas al mismo tiempo, formando una V.",
                         "Baja con control."],
                 howToEN: ["Lie down with arms and legs extended.",
                         "Raise arms and legs together into a V.",
                         "Lower with control."],
                 timed: false, base: 8),
        Exercise(id: "bridge", nameES: "Puente de glúteos", nameEN: "Glute Bridge", symbol: "figure.strengthtraining.traditional",
                 howToES: ["Acuéstate con las rodillas dobladas.",
                         "Sube la cadera apretando glúteos y abdomen.",
                         "Baja despacio."],
                 howToEN: ["Lie down with knees bent.",
                         "Lift your hips, squeezing glutes and abs.",
                         "Lower slowly."],
                 timed: false, base: 12),
        Exercise(id: "superman", nameES: "Superman", nameEN: "Superman", symbol: "figure.taichi",
                 howToES: ["Acuéstate boca abajo con los brazos al frente.",
                         "Sube brazos y piernas al mismo tiempo.",
                         "Aguanta y respira. Fortalece la espalda baja."],
                 howToEN: ["Lie face down with arms in front.",
                         "Lift arms and legs at the same time.",
                         "Hold and breathe. Strengthens your lower back."],
                 timed: true, base: 20)
    ]

    /// Estiramientos al final (a la gente le encanta según las reseñas).
    static let stretches: [Exercise] = [
        Exercise(id: "cobra", nameES: "Estiramiento cobra", nameEN: "Cobra Stretch", symbol: "figure.yoga",
                 howToES: ["Acuéstate boca abajo con las manos bajo los hombros.",
                         "Estira los brazos y sube el pecho.",
                         "Siente cómo se estira el abdomen."],
                 howToEN: ["Lie face down with hands under your shoulders.",
                         "Straighten your arms and lift your chest.",
                         "Feel the stretch in your abs."],
                 timed: true, base: 30, isStretch: true),
        Exercise(id: "child", nameES: "Postura del niño", nameEN: "Child's Pose", symbol: "figure.cooldown",
                 howToES: ["Siéntate sobre los talones.",
                         "Lleva el pecho al piso con los brazos al frente.",
                         "Respira profundo y relájate."],
                 howToEN: ["Sit back on your heels.",
                         "Lower your chest with arms forward.",
                         "Breathe deeply and relax."],
                 timed: true, base: 30, isStretch: true),
        Exercise(id: "twist", nameES: "Giro lumbar", nameEN: "Lower Back Twist", symbol: "figure.mind.and.body",
                 howToES: ["Acuéstate boca arriba.",
                         "Lleva las rodillas hacia un lado y mira al otro.",
                         "Cambia de lado a la mitad del tiempo."],
                 howToEN: ["Lie on your back.",
                         "Drop your knees to one side and look the other way.",
                         "Switch sides halfway."],
                 timed: true, base: 30, isStretch: true)
    ]
}

// MARK: - Plan de 30 días que sube poco a poco

enum WorkoutPlanner {
    static let restDays: Set<Int> = [4, 8, 12, 16, 20, 24, 28]

    static func day(_ day: Int, level: Level) -> WorkoutDay {
        if restDays.contains(day) {
            return WorkoutDay(day: day, level: level, isRest: true, items: [])
        }
        let pool = ExerciseLibrary.core
        let count = min(pool.count, 5 + level.index + (day > 15 ? 1 : 0))
        let start = (day * 3) % pool.count
        var items: [WorkoutItem] = []
        for i in 0..<count {
            let ex = pool[(start + i) % pool.count]
            items.append(WorkoutItem(id: items.count, exercise: ex, amount: amount(for: ex, day: day, level: level)))
        }
        for s in ExerciseLibrary.stretches {
            items.append(WorkoutItem(id: items.count, exercise: s, amount: s.base))
        }
        return WorkoutDay(day: day, level: level, isRest: false, items: items)
    }

    /// La intensidad sube ~3% cada día.
    static func amount(for ex: Exercise, day: Int, level: Level) -> Int {
        let progression = 1.0 + Double(day - 1) * 0.03
        let value = Double(ex.base) * level.multiplier * progression
        if ex.timed {
            return max(10, Int((value / 5).rounded()) * 5)
        }
        return max(4, Int(value.rounded()))
    }
}
