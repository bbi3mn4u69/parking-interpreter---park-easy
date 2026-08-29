import SwiftUI

struct DurationScreen: View {
    @Bindable var model: ParkingFlowModel
    @State private var showsCustomDuration = false
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    private let commonDurations = [15, 30, 60, 120]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                ScreenHeader(
                    title: "How long will you stay?",
                    supportingText: "Select your planned parking duration."
                )

                arrivalSummary
                    .padding(.top, 22)

                Text("Choose a duration")
                    .font(.subheadline.weight(.bold))
                    .padding(.top, 25)
                    .padding(.leading, 3)
                    .padding(.bottom, 10)

                LazyVGrid(
                    columns: durationColumns,
                    spacing: 11
                ) {
                    ForEach(commonDurations, id: \.self) { minutes in
                        DurationOptionCard(
                            title: compactDuration(minutes),
                            leaveTime: leaveTime(after: minutes),
                            isSelected: model.durationMinutes == minutes
                        ) {
                            model.durationMinutes = minutes
                        }
                    }
                }

                DurationOptionCard(
                    title: customTitle,
                    leaveTime: isCustomSelected ? leaveTime(after: model.durationMinutes) : nil,
                    isSelected: isCustomSelected
                ) {
                    showsCustomDuration = true
                }
                .padding(.top, 11)

                HStack(alignment: .top, spacing: 9) {
                    TablerIcon(name: .infoCircle)
                        .foregroundStyle(Color.warningAmber)
                        .frame(width: 18, height: 18)
                    Text(limitMessage)
                }
                    .font(.caption)
                    .foregroundStyle(Color(red: 78 / 255, green: 85 / 255, blue: 94 / 255))
                    .padding(.horizontal, 3)
                    .padding(.top, 14)
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 96)
        }
        .background(Color.appPaper.ignoresSafeArea())
        .navigationTitle("Duration")
        .navigationBarTitleDisplayMode(.inline)
        .safeAreaInset(edge: .bottom) {
            PrimaryActionButton(title: "Check Parking") {
                model.checkParking()
            }
            .padding(.horizontal, 24)
            .padding(.vertical, 16)
            .background(Color.appPaper)
        }
        .sheet(isPresented: $showsCustomDuration) {
            CustomDurationSheet(initialMinutes: model.durationMinutes) { minutes in
                model.durationMinutes = minutes
            }
            .presentationDetents([.medium])
        }
    }

    private var arrivalSummary: some View {
        HStack(spacing: 13) {
            TablerIcon(name: .clock)
                .foregroundStyle(Color.actionBlue)
                .frame(width: 20, height: 20)
                .frame(width: 42, height: 42)
                .background(Color.blueSoft, in: RoundedRectangle(cornerRadius: 13))

            VStack(alignment: .leading, spacing: 3) {
                Text("Arriving")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(Color.secondary)
                Text(model.arrival, format: .dateTime.weekday(.wide).hour().minute())
                    .font(.body.weight(.semibold))
                    .foregroundStyle(Color.appInk)
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .appCard(cornerRadius: 19)
        .accessibilityElement(children: .combine)
    }

    private var isCustomSelected: Bool {
        !commonDurations.contains(model.durationMinutes)
    }

    private var durationColumns: [GridItem] {
        let count = dynamicTypeSize.isAccessibilitySize ? 1 : 2
        return Array(repeating: GridItem(.flexible()), count: count)
    }

    private var customTitle: String {
        isCustomSelected ? ParkingDisplay.duration(model.durationMinutes) : "Custom"
    }

    private var limitMessage: String {
        guard let sign = model.selectedSign else { return "Review the recognised sign before checking parking." }
        switch sign.parkingType {
        case .timeLimited(let minutes):
            return "The sign allows a maximum stay of \(ParkingDisplay.duration(minutes)) during active times."
        case .permitZone:
            return "This area is controlled by a permit restriction during active times."
        case .noStopping:
            return "No Stopping means parking is not permitted while the restriction is active."
        case .clearway:
            return "Clearway restrictions prohibit parking during active times."
        }
    }

    private func compactDuration(_ minutes: Int) -> String {
        switch minutes {
        case 60: "1 hr"
        case 120: "2 hr"
        default: "\(minutes) min"
        }
    }

    private func leaveTime(after minutes: Int) -> String {
        model.arrival
            .addingTimeInterval(TimeInterval(minutes * 60))
            .formatted(date: .omitted, time: .shortened)
    }
}

private struct CustomDurationSheet: View {
    @State private var hours: Int
    @State private var minutes: Int
    let onSave: (Int) -> Void
    @Environment(\.dismiss) private var dismiss

    init(initialMinutes: Int, onSave: @escaping (Int) -> Void) {
        _hours = State(initialValue: initialMinutes / 60)
        _minutes = State(initialValue: initialMinutes % 60)
        self.onSave = onSave
    }

    var body: some View {
        NavigationStack {
            HStack {
                Picker("Hours", selection: $hours) {
                    ForEach(0...8, id: \.self) { hour in
                        Text("\(hour) hr").tag(hour)
                    }
                }
                Picker("Minutes", selection: $minutes) {
                    ForEach([0, 15, 30, 45], id: \.self) { minute in
                        Text("\(minute) min").tag(minute)
                    }
                }
            }
            .pickerStyle(.wheel)
            .padding(.horizontal)
            .navigationTitle("Custom duration")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") {
                        onSave(hours * 60 + minutes)
                        dismiss()
                    }
                    .disabled(hours == 0 && minutes == 0)
                }
            }
        }
    }
}
