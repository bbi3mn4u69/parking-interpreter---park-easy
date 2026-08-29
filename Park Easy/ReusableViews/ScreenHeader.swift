import SwiftUI

struct ScreenHeader: View {
    let title: String
    let supportingText: String

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.largeTitle.bold())
                .tracking(-1.1)
                .foregroundStyle(Color.appInk)
                .accessibilityAddTraits(.isHeader)

            Text(supportingText)
                .font(.body)
                .foregroundStyle(Color.appMuted)
                .lineSpacing(3)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
