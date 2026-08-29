import SwiftUI

struct CaptureScreen: View {
    let model: ParkingFlowModel

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                ScreenHeader(
                    title: "Scan Parking Sign",
                    supportingText: "Fit the whole sign inside the frame."
                )
                .padding(.bottom, 19)

                cameraPlaceholder

                VStack(spacing: 10) {
                    PrimaryActionButton(title: "Take Photo", systemImage: "camera.fill") {
                        model.recogniseSample(imageData: nil)
                    }
                    .accessibilityHint("Continues with the simulated sample parking sign")

                    PrimaryActionButton(
                        title: "Choose from Photos",
                        systemImage: "photo.on.rectangle",
                        appearance: .secondary
                    ) {
                        model.recogniseSample(imageData: nil)
                    }
                    .accessibilityHint("Continues with the simulated sample parking sign")
                }
                .padding(.top, 17)

                Text("Sign recognition is simulated in this UI prototype.")
                    .font(.caption)
                    .foregroundStyle(Color.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.top, 11)
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 24)
        }
        .background(Color.appPaper.ignoresSafeArea())
        .navigationTitle("Parking Signs")
        .navigationBarTitleDisplayMode(.inline)
    }

    private var cameraPlaceholder: some View {
        ZStack(alignment: .bottom) {
            LinearGradient(
                colors: [
                    Color(red: 126 / 255, green: 145 / 255, blue: 148 / 255),
                    Color(red: 63 / 255, green: 76 / 255, blue: 79 / 255)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            ParkingSignArtwork()
                .frame(maxHeight: .infinity)

            FocusCornerOverlay()
                .stroke(Color.white, style: StrokeStyle(lineWidth: 3, lineCap: .round))
                .accessibilityHidden(true)

            Label("Hold steady and avoid glare", systemImage: "sun.max.fill")
                .font(.caption.weight(.semibold))
                .foregroundStyle(Color.white)
                .padding(.horizontal, 13)
                .padding(.vertical, 9)
                .background(Color.black.opacity(0.68), in: Capsule())
                .padding(.bottom, 22)
        }
        .aspectRatio(392 / 444, contentMode: .fit)
        .frame(maxWidth: .infinity)
        .clipShape(RoundedRectangle(cornerRadius: 28))
        .accessibilityElement(children: .combine)
    }
}

private struct FocusCornerOverlay: Shape {
    func path(in rect: CGRect) -> Path {
        let inset: CGFloat = 24
        let length: CGFloat = 40
        var path = Path()
        path.move(to: CGPoint(x: inset, y: inset + length))
        path.addLine(to: CGPoint(x: inset, y: inset))
        path.addLine(to: CGPoint(x: inset + length, y: inset))
        path.move(to: CGPoint(x: rect.maxX - inset - length, y: inset))
        path.addLine(to: CGPoint(x: rect.maxX - inset, y: inset))
        path.addLine(to: CGPoint(x: rect.maxX - inset, y: inset + length))
        path.move(to: CGPoint(x: inset, y: rect.maxY - inset - length))
        path.addLine(to: CGPoint(x: inset, y: rect.maxY - inset))
        path.addLine(to: CGPoint(x: inset + length, y: rect.maxY - inset))
        path.move(to: CGPoint(x: rect.maxX - inset - length, y: rect.maxY - inset))
        path.addLine(to: CGPoint(x: rect.maxX - inset, y: rect.maxY - inset))
        path.addLine(to: CGPoint(x: rect.maxX - inset, y: rect.maxY - inset - length))
        return path
    }
}
