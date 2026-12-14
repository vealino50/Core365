import Foundation
import UserNotifications

enum ReminderManager {
    static func requestPermission() async -> Bool {
        (try? await UNUserNotificationCenter.current()
            .requestAuthorization(options: [.alert, .sound, .badge])) ?? false
    }

    /// Recordatorio diario amable a la hora que elija el usuario.
    static func scheduleDaily(at date: Date) {
        let center = UNUserNotificationCenter.current()
        center.removePendingNotificationRequests(withIdentifiers: ["daily"])

        let content = UNMutableNotificationContent()
        content.title = L("¡Hora de entrenar! 💪", "Time to work out! 💪")
        content.body = L("Tu rutina de hoy toma solo unos minutos. ¡No rompas tu racha!", "Today's workout takes just a few minutes. Keep your streak going!")
        content.sound = .default

        let parts = Calendar.current.dateComponents([.hour, .minute], from: date)
        var dc = DateComponents()
        dc.hour = parts.hour
        dc.minute = parts.minute
        let trigger = UNCalendarNotificationTrigger(dateMatching: dc, repeats: true)
        center.add(UNNotificationRequest(identifier: "daily", content: content, trigger: trigger))
    }

    static func cancelDaily() {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: ["daily"])
    }

    /// Aviso 1 día antes de que termine la prueba gratis (sin cobros por sorpresa).
    static func scheduleTrialEndingReminder(purchaseDate: Date, trialDays: Int, price: String) {
        guard trialDays > 1,
              let fire = Calendar.current.date(byAdding: .day, value: trialDays - 1, to: purchaseDate),
              fire.timeIntervalSinceNow > 60 else { return }

        let content = UNMutableNotificationContent()
        content.title = L("Tu prueba gratis termina mañana", "Your free trial ends tomorrow")
        content.body = L("Mañana se cobrará \(price) al mes. Si no quieres seguir, cancela en Ajustes > tu nombre > Suscripciones.", "Tomorrow you'll be charged \(price)/month. To stop, cancel in Settings > your name > Subscriptions.")
        content.sound = .default

        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: fire.timeIntervalSinceNow, repeats: false)
        UNUserNotificationCenter.current()
            .add(UNNotificationRequest(identifier: "trialEnding", content: content, trigger: trigger))
    }
}
