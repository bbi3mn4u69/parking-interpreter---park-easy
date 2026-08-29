import SwiftUI
import UIKit

struct ReviewScreen: View {
    @Bindable var model: ParkingFlowModel
    @State private var editingField: RecognisedRuleField?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                reviewHero
                    .padding(.top, 11)
                    .padding(.bottom, 19)

                Text("RECOGNISED RULES")
                    .font(.caption.weight(.bold))
                    .tracking(0.65)
                    .foregroundStyle(Color.secondary)
                    .padding(.leading, 3)
                    .padding(.bottom, 10)

                recognisedRules

                HStack(spacing: 7) {
                    TablerIcon(name: .pencil)
                        .frame(width: 16, height: 16)
                    Text("Tap any row to correct a recognised detail.")
                }
                    .font(.caption)
                    .foregroundStyle(Color(red: 86 / 255, green: 92 / 255, blue: 101 / 255))
                    .padding(.horizontal, 4)
                    .padding(.top, 11)
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 96)
        }
        .background(Color.appPaper.ignoresSafeArea())
        .navigationTitle("Review")
        .navigationBarTitleDisplayMode(.inline)
        .safeAreaInset(edge: .bottom) {
            PrimaryActionButton(title: "Continue") {
                model.continueToArrival()
            }
            .padding(.horizontal, 24)
            .padding(.vertical, 16)
            .background(Color.appPaper)
        }
        .sheet(item: $editingField) { field in
            RuleEditorSheet(
                field: field,
                sign: model.selectedSign ?? .oneHourWeekday
            ) { updatedSign in
                model.selectedSign = updatedSign
            }
            .presentationDetents([.medium])
        }
    }

    private var reviewHero: some View {
        HStack(spacing: 16) {
            reviewImage

            VStack(alignment: .leading, spacing: 6) {
                Text("Review Sign")
                    .font(.title.bold())
                    .tracking(-1)
                    .foregroundStyle(Color.appInk)
                    .accessibilityAddTraits(.isHeader)
                Text("Check the details before continuing.")
                    .font(.body)
                    .foregroundStyle(Color.appMuted)
                HStack(spacing: 6) {
                    TablerIcon(name: .circleCheck)
                        .frame(width: 17, height: 17)
                    Text("Sign found")
                }
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Color.successGreen)
            }
        }
    }

    @ViewBuilder
    private var reviewImage: some View {
        if let data = model.capturedImageData, let image = UIImage(data: data) {
            Image(uiImage: image)
                .resizable()
                .scaledToFit()
                .padding(4)
                .frame(width: 88, height: 112)
                .background(Color.white)
                .clipShape(RoundedRectangle(cornerRadius: 18))
                .accessibilityLabel("Captured parking sign")
        } else {
            ZStack {
                Color.black
                TablerIcon(name: .photo)
                    .foregroundStyle(Color.white.opacity(0.65))
                    .frame(width: 28, height: 28)
            }
                .frame(width: 88, height: 112)
                .clipShape(RoundedRectangle(cornerRadius: 18))
                .accessibilityLabel("No parking sign photo")
        }
    }

    private var recognisedRules: some View {
        let sign = model.selectedSign ?? .oneHourWeekday
        return VStack(spacing: 0) {
            RuleRow(
                title: "Parking type",
                value: sign.parkingType.reviewLabel,
                icon: .parking
            ) { editingField = .parkingType }
            Divider().padding(.leading, 63)
            RuleRow(
                title: "Active days",
                value: sign.activeDays.rawValue,
                icon: .calendar
            ) { editingField = .activeDays }
            Divider().padding(.leading, 63)
            RuleRow(
                title: "Active period",
                value: sign.activePeriod.displayLabel,
                icon: .clock
            ) { editingField = .activePeriod }
            Divider().padding(.leading, 63)
            RuleRow(
                title: "Parking condition",
                value: sign.parkingCondition.rawValue,
                icon: .lockCheck
            ) { editingField = .permit }
            Divider().padding(.leading, 63)
            RuleRow(
                title: "Applies toward",
                value: sign.zoneDirection.rawValue,
                icon: .arrowsLeftRight
            ) { editingField = .direction }
        }
        .appCard()
    }
}

private enum RecognisedRuleField: String, Identifiable {
    case parkingType = "Parking type"
    case activeDays = "Active days"
    case activePeriod = "Active period"
    case permit = "Parking condition"
    case direction = "Applies toward"

    var id: Self { self }
}

private struct RuleEditorSheet: View {
    let field: RecognisedRuleField
    let sign: ParkingSign
    let onSave: (ParkingSign) -> Void
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            List { choices }
                .navigationTitle(field.rawValue)
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Cancel") { dismiss() }
                    }
                }
        }
    }

    @ViewBuilder
    private var choices: some View {
        switch field {
        case .parkingType:
            choice("1P") { $0.parkingType = .timeLimited(minutes: 60) }
            choice("2P") { $0.parkingType = .timeLimited(minutes: 120) }
            choice("Permit Zone") { $0.parkingType = .permitZone }
            choice("No Stopping") { $0.parkingType = .noStopping }
            choice("Clearway") { $0.parkingType = .clearway }
        case .activeDays:
            ForEach(ActiveDayRule.allCases, id: \.self) { rule in
                choice(rule.rawValue) { $0.activeDays = rule }
            }
        case .activePeriod:
            choice("8:00 AM – 6:00 PM") {
                $0.activePeriod = TimeRange(start: TimeOfDay(hour: 8), end: TimeOfDay(hour: 18))
            }
            choice("7:00 AM – 9:00 AM") {
                $0.activePeriod = TimeRange(start: TimeOfDay(hour: 7), end: TimeOfDay(hour: 9))
            }
            choice("4:00 PM – 6:30 PM") {
                $0.activePeriod = TimeRange(
                    start: TimeOfDay(hour: 16),
                    end: TimeOfDay(hour: 18, minute: 30)
                )
            }
            choice("All day") { $0.activePeriod = .allDay }
        case .permit:
            ForEach(ParkingCondition.allCases, id: \.self) { condition in
                choice(condition.rawValue) { $0.parkingCondition = condition }
            }
        case .direction:
            ForEach(ParkingDirection.allCases, id: \.self) { direction in
                choice(direction.rawValue) { $0.zoneDirection = direction }
            }
        }
    }

    private func choice(
        _ title: String,
        update: @escaping (inout ParkingSign) -> Void
    ) -> some View {
        Button(title) {
            var updatedSign = sign
            update(&updatedSign)
            onSave(updatedSign)
            dismiss()
        }
    }
}
