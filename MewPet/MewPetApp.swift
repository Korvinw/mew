import SwiftUI
import PetCore
import PetShared

@main
struct MewPetApp: App {
    @State private var engine = PetEngine.shared

    init() {
        NotificationCoordinator.shared.register()
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(engine)
                .preferredColorScheme(.light)
        }
    }
}
