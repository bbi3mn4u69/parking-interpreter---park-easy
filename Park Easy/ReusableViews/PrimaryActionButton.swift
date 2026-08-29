import SwiftUI

enum ActionButtonAppearance {
    case primary
    case secondary
}

struct PrimaryActionButton: View {
    let title: String
    var systemImage: String?
    var appearance: ActionButtonAppearance = .primary
    var isDisabled = false
    let action: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.colorSchemeContrast) private var contrast

    var body: some View {
        Button(action: action) {
            ActionButtonLabel(title: title, systemImage: systemImage)
        }
        .buttonStyle(AppActionButtonStyle(
            appearance: appearance,
            reduceMotion: reduceMotion,
            increasedContrast: contrast == .increased
        ))
        .disabled(isDisabled)
        .accessibilityInputLabels([title])
    }
}

struct ActionButtonLabel: View {
    let title: String
    var systemImage: String?

    var body: some View {
        HStack(spacing: 9) {
            if let systemImage {
                Image(systemName: systemImage)
                    .font(.system(size: 20, weight: .semibold))
            }

            Text(title)
                .font(.headline.weight(.bold))
                .tracking(-0.2)
        }
        .frame(maxWidth: .infinity, minHeight: 58)
        .contentShape(Rectangle())
    }
}

struct AppActionButtonStyle: ButtonStyle {
    let appearance: ActionButtonAppearance
    let reduceMotion: Bool
    let increasedContrast: Bool

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .foregroundStyle(appearance == .primary ? Color.white : Color.actionBlue)
            .background(fill(isPressed: configuration.isPressed), in: RoundedRectangle(cornerRadius: 17))
            .overlay {
                if appearance == .secondary && increasedContrast {
                    RoundedRectangle(cornerRadius: 17)
                        .strokeBorder(Color.actionBlue, lineWidth: 2)
                }
            }
            .shadow(
                color: appearance == .primary ? Color.actionBlue.opacity(0.20) : .clear,
                radius: 10,
                y: 8
            )
            .scaleEffect(configuration.isPressed ? 0.975 : 1)
            .opacity(configuration.isPressed && appearance == .secondary ? 0.82 : 1)
            .animation(reduceMotion ? nil : .easeOut(duration: 0.1), value: configuration.isPressed)
    }

    private func fill(isPressed: Bool) -> Color {
        switch appearance {
        case .primary:
            isPressed ? .pressedBlue : .actionBlue
        case .secondary:
            .blueSoft
        }
    }
}
