import SwiftUI
import WidgetKit
import AppIntents
import PetShared

// Controls for Control Center, the Lock Screen and the Action button (iOS 18+).
// They reuse the widget intents: a tap runs the action without opening the app.

@available(iOS 18.0, *)
struct PetCatControl: ControlWidget {
    var body: some ControlWidgetConfiguration {
        StaticControlConfiguration(kind: "com.mewpet.control.pet") {
            ControlWidgetButton(action: PetCatIntent()) {
                Label("Погладить котика", systemImage: "hand.tap.fill")
            }
        }
        .displayName("Погладить котика")
        .description("Котик получает ласку и становится добрее.")
    }
}

@available(iOS 18.0, *)
struct PetFocusControl: ControlWidget {
    var body: some ControlWidgetConfiguration {
        StaticControlConfiguration(kind: "com.mewpet.control.focus") {
            ControlWidgetButton(action: StartFocusIntent()) {
                Label("Фокус с котиком", systemImage: "timer")
            }
        }
        .displayName("Фокус с котиком")
        .description("Запускает таймер фокуса. Котик работает вместе с вами.")
    }
}

@available(iOS 18.0, *)
struct PetBreakControl: ControlWidget {
    var body: some ControlWidgetConfiguration {
        StaticControlConfiguration(kind: "com.mewpet.control.break") {
            ControlWidgetButton(action: StartBreakIntent()) {
                Label("Перерыв с котиком", systemImage: "cup.and.saucer.fill")
            }
        }
        .displayName("Перерыв с котиком")
        .description("Запускает короткий перерыв.")
    }
}
