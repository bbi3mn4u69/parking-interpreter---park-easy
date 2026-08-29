import SwiftUI

extension Color {
    static let appInk = Color(red: 16 / 255, green: 18 / 255, blue: 22 / 255)
    static let appMuted = Color(red: 82 / 255, green: 88 / 255, blue: 97 / 255)
    static let appPaper = Color(red: 246 / 255, green: 245 / 255, blue: 241 / 255)
    static let appCard = Color.white
    static let appLine = Color(red: 222 / 255, green: 222 / 255, blue: 216 / 255)
    static let actionBlue = Color(red: 21 / 255, green: 94 / 255, blue: 239 / 255)
    static let pressedBlue = Color(red: 13 / 255, green: 73 / 255, blue: 200 / 255)
    static let blueSoft = Color(red: 234 / 255, green: 241 / 255, blue: 255 / 255)
    static let successGreen = Color(red: 24 / 255, green: 121 / 255, blue: 78 / 255)
    static let successSurface = Color(red: 244 / 255, green: 248 / 255, blue: 245 / 255)
    static let successHalo = Color(red: 223 / 255, green: 242 / 255, blue: 231 / 255)
    static let successDark = Color(red: 19 / 255, green: 36 / 255, blue: 28 / 255)
    static let successMint = Color(red: 138 / 255, green: 224 / 255, blue: 182 / 255)
    static let warningAmber = Color(red: 179 / 255, green: 116 / 255, blue: 0 / 255)
    static let signRed = Color(red: 213 / 255, green: 44 / 255, blue: 56 / 255)
    static let dangerRed = Color(red: 139 / 255, green: 31 / 255, blue: 48 / 255)
    static let dangerSurface = Color(red: 253 / 255, green: 244 / 255, blue: 244 / 255)
    static let dangerHalo = Color(red: 239 / 255, green: 223 / 255, blue: 222 / 255)
}

extension View {
    func appCard(cornerRadius: CGFloat = 22) -> some View {
        modifier(AppCardModifier(cornerRadius: cornerRadius))
    }
}

private struct AppCardModifier: ViewModifier {
    let cornerRadius: CGFloat
    @Environment(\.colorSchemeContrast) private var contrast

    func body(content: Content) -> some View {
        content
            .background(Color.appCard, in: RoundedRectangle(cornerRadius: cornerRadius))
            .overlay {
                RoundedRectangle(cornerRadius: cornerRadius)
                    .stroke(
                        contrast == .increased ? Color.secondary : Color.appLine,
                        lineWidth: contrast == .increased ? 2 : 1
                    )
            }
            .shadow(color: Color.black.opacity(0.045), radius: 9, y: 5)
    }
}
