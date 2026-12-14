import Foundation

/// Idioma de la app: automático (según el teléfono), español o inglés.
enum AppLanguage: String, CaseIterable, Identifiable {
    case system, es, en
    var id: String { rawValue }

    var label: String {
        switch self {
        case .system: return L("Automático", "Automatic")
        case .es: return "Español"
        case .en: return "English"
        }
    }
}

enum Lang {
    static let storageKey = "appLanguage"

    static var isSpanish: Bool {
        switch UserDefaults.standard.string(forKey: storageKey) ?? "system" {
        case "es": return true
        case "en": return false
        default: return (Locale.preferredLanguages.first ?? "en").hasPrefix("es")
        }
    }

    /// Voz para leer los ejercicios en voz alta.
    static var speechCode: String { isSpanish ? "es-MX" : "en-US" }
}

/// Devuelve el texto en español o en inglés.
func L(_ es: String, _ en: String) -> String {
    Lang.isSpanish ? es : en
}
