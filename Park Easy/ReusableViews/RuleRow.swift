import SwiftUI

struct RuleRow: View {
    let title: String
    let value: String
    let icon: TablerIconName
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 11) {
                TablerIcon(name: icon)
                    .foregroundStyle(Color(red: 47 / 255, green: 95 / 255, blue: 170 / 255))
                    .frame(width: 19, height: 19)
                    .frame(width: 36, height: 36)
                    .background(
                        Color(red: 238 / 255, green: 243 / 255, blue: 251 / 255),
                        in: RoundedRectangle(cornerRadius: 11)
                    )
                    .accessibilityHidden(true)

                VStack(alignment: .leading, spacing: 3) {
                    Text(title)
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(Color.secondary)
                    Text(value)
                        .font(.body.weight(.semibold))
                        .foregroundStyle(Color.appInk)
                        .multilineTextAlignment(.leading)
                }

                Spacer(minLength: 8)

                TablerIcon(name: .chevronRight)
                    .foregroundStyle(Color.secondary)
                    .frame(width: 18, height: 18)
            }
            .padding(.horizontal, 16)
            .frame(maxWidth: .infinity, minHeight: 72, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(title), \(value)")
        .accessibilityHint("Opens choices to correct this recognised detail")
        .accessibilityInputLabels([title, "Edit \(title)"])
    }
}
