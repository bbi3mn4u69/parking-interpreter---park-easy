import SwiftUI

enum TablerIconName: String {
    case alertTriangle = "alert-triangle"
    case arrowsLeftRight = "arrows-left-right"
    case calendar
    case camera
    case check
    case chevronRight = "chevron-right"
    case circleCheck = "circle-check"
    case clock
    case focus
    case infoCircle = "info-circle"
    case lockCheck = "lock-check"
    case parking
    case pencil
    case photo
    case shieldCheck = "shield-check"
    case sun
    case x

    fileprivate var assetName: String {
        "tabler-\(rawValue)"
    }
}

struct TablerIcon: View {
    let name: TablerIconName

    var body: some View {
        Image(name.assetName)
            .resizable()
            .renderingMode(.template)
            .scaledToFit()
            .accessibilityHidden(true)
    }
}
