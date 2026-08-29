import SwiftUI

struct ResultScreen: View {
    let model: ParkingFlowModel
    let sign: ParkingSign
    let result: ParkingEvaluation
    @AccessibilityFocusState private var resultHasFocus: Bool

    private var presentation: ParkingResultPresentation {
        ParkingResultPresentation(evaluation: result)
    }

    var body: some View {
        ZStack(alignment: .top) {
            background

            ScrollView {
                VStack(spacing: 0) {
                    resultHeader
                    instructionCard
                        .padding(.top, 23)
                    summaryCard
                        .padding(.top, 14)
                }
                .padding(.horizontal, 24)
                .padding(.top, 30)
                .padding(.bottom, 24)
            }
        }
        .navigationTitle("Parking Result")
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(true)
        .toolbarBackground(haloColor, for: .navigationBar)
        .toolbarBackground(.visible, for: .navigationBar)
        .safeAreaInset(edge: .bottom, spacing: 0) {
            PrimaryActionButton(title: "Scan Another Sign", systemImage: "camera") {
                model.reset()
            }
            .padding(.horizontal, 24)
            .padding(.vertical, 16)
            .background(Color.appPaper)
        }
        .onAppear {
            resultHasFocus = true
        }
    }

    private var background: some View {
        Color.appPaper
            .ignoresSafeArea()
            .overlay(alignment: .topLeading) {
                Ellipse()
                    .fill(haloColor)
                    .frame(width: 620, height: 440)
                    .offset(x: -90, y: -70)
                    .accessibilityHidden(true)
            }
            .clipped()
    }

    private var haloColor: Color {
        presentation.isAllowed ? Color.successHalo : Color.dangerHalo
    }

    private var resultHeader: some View {
        VStack(spacing: 0) {
            Image(systemName: presentation.isAllowed ? "checkmark" : "xmark")
                .font(.system(size: 50, weight: .bold))
                .foregroundStyle(Color.white)
                .frame(width: 112, height: 112)
                .background(presentation.isAllowed ? Color.successGreen : Color.dangerRed, in: Circle())
                .shadow(
                    color: (presentation.isAllowed ? Color.successGreen : Color.dangerRed).opacity(0.22),
                    radius: 16,
                    y: 15
                )
                .accessibilityHidden(true)

            Text(presentation.kicker.uppercased())
                .font(.caption.weight(.black))
                .tracking(1.4)
                .foregroundStyle(presentation.isAllowed ? Color.successGreen : Color.dangerRed)
                .padding(.top, 20)
                .padding(.bottom, 7)

            Text(presentation.title)
                .font(.largeTitle.weight(.heavy))
                .tracking(-1.4)
                .multilineTextAlignment(.center)
                .foregroundStyle(Color.appInk)
                .frame(maxWidth: 330)
                .accessibilityAddTraits(.isHeader)

            Text(presentation.supportingText)
                .font(.title3.weight(.semibold))
                .foregroundStyle(Color(red: 57 / 255, green: 64 / 255, blue: 59 / 255))
                .multilineTextAlignment(.center)
                .padding(.top, 13)
        }
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .combine)
        .accessibilityLabel(resultAnnouncement)
        .accessibilityFocused($resultHasFocus)
    }

    private var instructionCard: some View {
        HStack(spacing: 16) {
            VStack(alignment: .leading, spacing: 4) {
                Text(presentation.deadline == nil ? presentation.instructionPrefix : "Parking ends")
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(Color.white.opacity(0.72))

                if let deadline = presentation.deadline {
                    Text("\(presentation.instructionPrefix) \(deadline.formatted(date: .omitted, time: .shortened))")
                        .font(.title2.bold())
                        .tracking(-0.6)
                        .foregroundStyle(Color.white)
                } else {
                    Text(presentation.fallbackInstruction)
                        .font(.title3.bold())
                        .foregroundStyle(Color.white)
                }
            }

            Spacer(minLength: 8)

            Image(systemName: presentation.deadline == nil ? "exclamationmark.triangle.fill" : "clock.fill")
                .font(.system(size: 28, weight: .semibold))
                .foregroundStyle(presentation.isAllowed ? Color.successMint : Color(red: 255 / 255, green: 178 / 255, blue: 186 / 255))
                .accessibilityHidden(true)
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(presentation.isAllowed ? Color.successDark : Color(red: 57 / 255, green: 20 / 255, blue: 27 / 255), in: RoundedRectangle(cornerRadius: 22))
        .shadow(color: Color.black.opacity(0.16), radius: 14, y: 12)
        .accessibilityElement(children: .combine)
    }

    private var summaryCard: some View {
        AdaptiveSummaryLayout(
            minimumHorizontalGap: 20,
            stackedSpacing: 4,
            rowSpacing: 20
        ) {
            summaryLabel("Sign restriction")
            summaryValue("\(sign.parkingType.compactLabel) · \(sign.activeDays.rawValue)")
            summaryLabel("Arrival")
            summaryValue(model.arrival.formatted(.dateTime.weekday(.wide).hour().minute()))
            summaryLabel("Planned duration")
            summaryValue(ParkingDisplay.duration(model.durationMinutes))
        }
        .padding(16)
        .frame(maxWidth: .infinity)
        .appCard(cornerRadius: 20)
        .accessibilityElement(children: .combine)
    }

    private func summaryLabel(_ text: String) -> some View {
        Text(text)
            .font(.subheadline)
            .foregroundStyle(Color.secondary)
    }

    private func summaryValue(_ text: String) -> some View {
        Text(text)
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(Color.appInk)
    }

    private var resultAnnouncement: String {
        let instruction = if let deadline = presentation.deadline {
            "\(presentation.instructionPrefix) \(deadline.formatted(date: .omitted, time: .shortened))."
        } else {
            presentation.fallbackInstruction
        }
        return "\(presentation.kicker). \(presentation.title). \(presentation.supportingText) \(instruction)"
    }
}
