import SwiftUI

struct DurationOptionCard: View {
    let title: String
    var leaveTime: String?
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            ZStack(alignment: .topTrailing) {
                VStack(alignment: .leading, spacing: 5) {
                    Text(title)
                        .font(.title3.bold())
                        .tracking(-0.4)
                        .foregroundStyle(isSelected ? Color(red: 16 / 255, green: 63 / 255, blue: 153 / 255) : .appInk)

                    if let leaveTime {
                        Text("Leave \(leaveTime)")
                            .font(.caption.weight(.medium))
                            .foregroundStyle(Color.secondary)
                    }
                }
                .frame(maxWidth: .infinity, minHeight: 61, alignment: .leading)

                if isSelected {
                    Image(systemName: "checkmark")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundStyle(Color.white)
                        .frame(width: 22, height: 22)
                        .background(Color.actionBlue, in: Circle())
                        .accessibilityHidden(true)
                }
            }
            .padding(14)
            .frame(maxWidth: .infinity, minHeight: 91, alignment: .leading)
            .background(isSelected ? Color.blueSoft : Color.appCard, in: RoundedRectangle(cornerRadius: 19))
            .overlay {
                RoundedRectangle(cornerRadius: 19)
                    .stroke(isSelected ? Color.actionBlue : Color.appLine, lineWidth: isSelected ? 2 : 1.5)
            }
            .shadow(color: isSelected ? Color.actionBlue.opacity(0.11) : .clear, radius: 8.5, y: 7)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(title)
        .accessibilityValue(accessibilityValue)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
        .accessibilityInputLabels([title, "Select \(title)"])
    }

    private var accessibilityValue: String {
        [isSelected ? "Selected" : nil, leaveTime.map { "Leave at \($0)" }]
            .compactMap { $0 }
            .joined(separator: ", ")
    }
}
