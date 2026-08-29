import AVFoundation
import SwiftUI
import UIKit

struct CaptureScreen: View {
    let model: ParkingFlowModel

    @State private var isCameraPresented = false
    @State private var showsSamplePicker = false
    @State private var issue: CaptureIssue?
    @AccessibilityFocusState private var focusedControl: FocusedControl?
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency
    @Environment(\.openURL) private var openURL

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                ScreenHeader(
                    title: "Scan Parking Sign",
                    supportingText: "Fit the whole sign inside the frame."
                )
                .padding(.bottom, 19)

                cameraPreview

                VStack(spacing: 10) {
                    PrimaryActionButton(title: "Take Photo", icon: .camera) {
                        requestCamera()
                    }
                    .accessibilityFocused($focusedControl, equals: .camera)
                    .accessibilityHint("Opens the camera to photograph a parking sign")

                    PrimaryActionButton(
                        title: "Choose from Photos",
                        icon: .photo,
                        appearance: .secondary
                    ) {
                        showsSamplePicker = true
                    }
                    .accessibilityHint("Opens the bundled sample parking signs")
                    .accessibilityFocused($focusedControl, equals: .photos)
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
        .fullScreenCover(isPresented: $isCameraPresented) {
            CameraPicker(isPresented: $isCameraPresented, onCapture: importCapturedImage)
                .ignoresSafeArea()
        }
        .sheet(isPresented: $showsSamplePicker) {
            SampleSignPickerScreen(model: model)
        }
        .alert(item: $issue, content: issueAlert)
    }

    private var cameraPreview: some View {
        ZStack(alignment: .bottom) {
            Color.black

            if let data = model.capturedImageData, let image = UIImage(data: data) {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFit()
                    .accessibilityLabel("Selected parking sign photo")
            } else {
                VStack(spacing: 12) {
                    TablerIcon(name: .focus)
                        .frame(width: 52, height: 52)
                    Text("No sign selected")
                        .font(.subheadline.weight(.semibold))
                }
                .foregroundStyle(Color.white.opacity(0.62))
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .padding(.bottom, 52)
                .accessibilityElement(children: .combine)
            }

            FocusCornerOverlay()
                .stroke(Color.white, style: StrokeStyle(lineWidth: 3, lineCap: .round))
                .accessibilityHidden(true)

            HStack(spacing: 6) {
                TablerIcon(name: .sun)
                    .frame(width: 16, height: 16)
                Text("Hold steady and avoid glare")
            }
                .font(.caption.weight(.semibold))
                .foregroundStyle(Color.white)
                .padding(.horizontal, 13)
                .padding(.vertical, 9)
                .background(Color.black.opacity(reduceTransparency ? 1 : 0.68), in: Capsule())
                .padding(.bottom, 22)
        }
        .aspectRatio(392 / 444, contentMode: .fit)
        .frame(maxWidth: .infinity)
        .clipShape(RoundedRectangle(cornerRadius: 28))
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Parking sign camera frame")
        .accessibilityHint("Hold the phone steady and avoid glare")
    }

    private func requestCamera() {
        guard UIImagePickerController.isSourceTypeAvailable(.camera) else {
            issue = .cameraUnavailable
            return
        }

        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .authorized:
            isCameraPresented = true
        case .notDetermined:
            Task {
                if await AVCaptureDevice.requestAccess(for: .video) {
                    isCameraPresented = true
                } else {
                    issue = .cameraDenied
                }
            }
        case .denied, .restricted:
            issue = .cameraDenied
        @unknown default:
            issue = .cameraDenied
        }
    }

    private func importCapturedImage(_ image: UIImage) {
        guard let sourceData = image.jpegData(compressionQuality: 0.92),
              let displayData = ParkingImageProcessor.displayData(from: sourceData),
              model.recogniseImage(imageData: displayData) else {
            issue = .imageImportFailed
            return
        }
    }

    private func issueAlert(_ issue: CaptureIssue) -> Alert {
        switch issue {
        case .cameraUnavailable:
            Alert(
                title: Text("Camera Unavailable"),
                message: Text("The camera is not available on this device. You can continue with the sample sign."),
                primaryButton: .default(Text("Use Sample Sign")) {
                    showsSamplePicker = true
                },
                secondaryButton: .cancel {
                    focusedControl = .camera
                }
            )
        case .cameraDenied:
            Alert(
                title: Text("Camera Access Needed"),
                message: Text("Allow camera access in Settings, or continue with the sample sign."),
                primaryButton: .default(Text("Open Settings")) {
                    guard let url = URL(string: UIApplication.openSettingsURLString) else { return }
                    openURL(url)
                },
                secondaryButton: .default(Text("Use Sample Sign")) {
                    showsSamplePicker = true
                }
            )
        case .imageImportFailed:
            Alert(
                title: Text("Photo Could Not Be Loaded"),
                message: Text("Choose another image, or take a new photo."),
                dismissButton: .default(Text("Try Again")) {
                    focusedControl = .photos
                }
            )
        }
    }
}

private enum FocusedControl: Hashable {
    case camera
    case photos
}

private enum CaptureIssue: String, Identifiable {
    case cameraUnavailable
    case cameraDenied
    case imageImportFailed

    var id: String { rawValue }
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
