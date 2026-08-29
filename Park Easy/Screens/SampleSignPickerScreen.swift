import SwiftUI
import UIKit

struct SampleSignPickerScreen: View {
    let model: ParkingFlowModel
    @Environment(\.dismiss) private var dismiss

    private let samples: [ParkingSignSample]

    init(model: ParkingFlowModel, bundle: Bundle = .main) {
        self.model = model
        samples = (try? ParkingSignSampleCatalog.load(bundle: bundle)) ?? []
    }

    var body: some View {
        NavigationStack {
            Group {
                if samples.isEmpty {
                    ContentUnavailableView(
                        "Sample Signs Unavailable",
                        systemImage: "exclamationmark.triangle",
                        description: Text("The bundled parking-sign catalog could not be loaded.")
                    )
                } else {
                    ScrollView {
                        LazyVGrid(
                            columns: [GridItem(.adaptive(minimum: 145), spacing: 14)],
                            spacing: 14
                        ) {
                            ForEach(samples) { sample in
                                sampleButton(sample)
                            }
                        }
                        .padding(20)
                    }
                    .background(Color.appPaper.ignoresSafeArea())
                }
            }
            .navigationTitle("Choose Parking Sign")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
        }
    }

    private func sampleButton(_ sample: ParkingSignSample) -> some View {
        Button {
            guard let imageData = sample.imageData() else { return }
            model.recognise(sample: sample, imageData: imageData)
            dismiss()
        } label: {
            VStack(alignment: .leading, spacing: 10) {
                sampleImage(sample)

                Text(sample.displayName)
                    .font(.headline)
                    .foregroundStyle(Color.appInk)

                Text("\(sample.sign.activeDays.rawValue) · \(sample.sign.activePeriod.displayLabel)")
                    .font(.caption)
                    .foregroundStyle(Color.appMuted)
                    .multilineTextAlignment(.leading)

                Text(sample.sign.zoneDirection.rawValue)
                    .font(.caption)
                    .foregroundStyle(Color.appMuted)

                if sample.sign.parkingCondition != .none {
                    Text(sample.sign.parkingCondition.rawValue)
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(Color.actionBlue)
                }
            }
            .padding(12)
            .frame(maxWidth: .infinity, alignment: .leading)
            .appCard(cornerRadius: 18)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(accessibilityLabel(for: sample))
        .accessibilityHint("Selects this sign and opens recognised details")
    }

    @ViewBuilder
    private func sampleImage(_ sample: ParkingSignSample) -> some View {
        if let data = sample.imageData(), let image = UIImage(data: data) {
            Image(uiImage: image)
                .resizable()
                .scaledToFit()
                .frame(maxWidth: .infinity, minHeight: 172, maxHeight: 172)
                .padding(8)
                .background(Color.white, in: RoundedRectangle(cornerRadius: 13))
        } else {
            Image(systemName: "photo.badge.exclamationmark")
                .font(.largeTitle)
                .foregroundStyle(Color.secondary)
                .frame(maxWidth: .infinity, minHeight: 172)
        }
    }

    private func accessibilityLabel(for sample: ParkingSignSample) -> String {
        [
            sample.displayName,
            sample.sign.activeDays.rawValue,
            sample.sign.activePeriod.displayLabel,
            sample.sign.parkingCondition.rawValue,
            sample.sign.zoneDirection.rawValue
        ].joined(separator: ", ")
    }
}
