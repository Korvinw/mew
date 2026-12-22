import WidgetKit
import SwiftUI
import PetShared

@main
struct MewPetWidgetsBundle: WidgetBundle {
    var body: some Widget {
        PetHomeWidget()
        PetLiveActivityWidget()
        if #available(iOS 18.0, *) {
            PetCatControl()
            PetFocusControl()
            PetBreakControl()
        }
    }
}
