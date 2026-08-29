import SwiftUI

struct ParkingSignArtwork: View {
    var compact = false

    var body: some View {
        VStack(spacing: compact ? 2 : 5) {
            Text("PARKING")
                .font(.system(size: compact ? 8 : 19, weight: .black))
                .foregroundStyle(Color.signRed)
            Text("1P")
                .font(.system(size: compact ? 30 : 80, weight: .black))
                .tracking(compact ? -2 : -6)
                .foregroundStyle(Color.appInk)
            Text("MON–FRI")
                .font(.system(size: compact ? 8 : 18, weight: .black))
                .foregroundStyle(Color.appInk)
            Text("8 AM–6 PM")
                .font(.system(size: compact ? 7 : 16, weight: .bold))
                .foregroundStyle(Color.appInk)
        }
        .padding(compact ? 5 : 8)
        .frame(width: compact ? 58 : 164, height: compact ? 82 : 232)
        .background(Color.white)
        .overlay {
            RoundedRectangle(cornerRadius: compact ? 4 : 8)
                .stroke(Color.signRed, lineWidth: compact ? 3 : 4)
        }
        .rotationEffect(.degrees(compact ? 0 : -1.4))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Sample one-hour parking sign, Monday to Friday, 8 AM to 6 PM")
    }
}
