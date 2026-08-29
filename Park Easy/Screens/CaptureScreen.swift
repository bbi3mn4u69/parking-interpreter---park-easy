import AVFoundation
import PhotosUI
import SwiftUI
import UIKit

struct CaptureScreen: View {
    let model: ParkingFlowModel

    @State private var selectedPhoto: PhotosPickerItem?
    @State private var isCameraPresented = false
    @State private var isImporting = false
    @State private var issue: CaptureIssue?
    @AccessibilityFocusState private var focusedControl: FocusedControl?
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency
    @Environment(\.colorSchemeContrast) private var contrast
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
                    PrimaryActionButton(title: "Take Photo", systemImage: "camera.fill") {
                        requestCamera()
                    }
                    .accessibilityFocused($focusedControl, equals: .camera)
                    .accessibilityHint("Opens the camera to photograph a parking sign")

                    PhotosPicker(selection: $selectedPhoto, matching: .images) {
                        ActionButtonLabel(
                            title: isImporting ? "Loading Photo" : "Choose from Photos",
                            systemImage: isImporting ? nil : "photo.on.rectangle"
                        )
                    }
                    .buttonStyle(AppActionButtonStyle(
                        appearance: .secondary,
                        reduceMotion: reduceMotion,
                        increasedContrast: contrast == .increased
                    ))
                    .disabled(isImporting)
                    .accessibilityLabel(isImporting ? "Loading photo" : "Choose from Photos")
                    .accessibilityHint("Opens the photo library to select a parking sign")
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
        .onChange(of: selectedPhoto) { _, item in
            guard let item else { return }
            Task { await importSelectedPhoto(item) }
        }
        .alert(item: $issue, content: issueAlert)
    }

    private var cameraPreview: some View {
        ZStack(alignment: .bottom) {
            LinearGradient(
                colors: [
                    Color(red: 126 / 255, green: 145 / 255, blue: 148 / 255),
                    Color(red: 63 / 255, green: 76 / 255, blue: 79 / 255)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            if let data = model.capturedImageData, let image = UIImage(data: data) {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
                    .accessibilityLabel("Selected parking sign photo")
            } else {
                ParkingSignArtwork()
                    .frame(maxHeight: .infinity)
            }

            FocusCornerOverlay()
                .stroke(Color.white, style: StrokeStyle(lineWidth: 3, lineCap: .round))
                .accessibilityHidden(true)

            Label("Hold steady and avoid glare", systemImage: "sun.max.fill")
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

    private func importSelectedPhoto(_ item: PhotosPickerItem) async {
        isImporting = true
        defer {
            isImporting = false
            selectedPhoto = nil
        }

        do {
            guard let sourceData = try await item.loadTransferable(type: Data.self),
                  !Task.isCancelled,
                  let displayData = ParkingImageProcessor.displayData(from: sourceData),
                  model.recogniseImage(imageData: displayData) else {
                issue = .imageImportFailed
                return
            }
        } catch is CancellationError {
            return
        } catch {
            issue = .imageImportFailed
        }
    }

    private func issueAlert(_ issue: CaptureIssue) -> Alert {
        switch issue {
        case .cameraUnavailable:
            Alert(
                title: Text("Camera Unavailable"),
                message: Text("The camera is not available on this device. You can continue with the sample sign."),
                primaryButton: .default(Text("Use Sample Sign")) {
                    model.recogniseSample(imageData: nil)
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
                    model.recogniseSample(imageData: nil)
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
