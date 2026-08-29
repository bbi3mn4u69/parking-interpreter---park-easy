import SwiftUI

struct RuleRow: View {
    let title: String
    let value: String
    let systemImage: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 11) {
                Image(systemName: systemImage)
                    .font(.system(size: 18, weight: .medium))
                    .foregroundStyle(Color(red: 47 / 255, green: 95 / 255, blue: 170 / 255))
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

                Image(systemName: "chevron.right")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(Color.secondary)
                    .accessibilityHidden(true)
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
