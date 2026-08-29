import SwiftUI

struct ArrivalScreen: View {
    @Bindable var model: ParkingFlowModel
    @State private var mode = ArrivalMode.now
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    private let calendar = Calendar.current

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                ScreenHeader(
                    title: "When will you park?",
                    supportingText: "Choose now, or set a planned arrival."
                )

                modeControl
                    .padding(.top, 24)

                dateCard
                    .padding(.top, 22)

                timeCard
                    .padding(.top, 13)
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 96)
        }
        .background(Color.appPaper.ignoresSafeArea())
        .navigationTitle("Arrival")
        .navigationBarTitleDisplayMode(.inline)
        .safeAreaInset(edge: .bottom) {
            PrimaryActionButton(title: "Continue") {
                model.continueToDuration()
            }
            .padding(.horizontal, 24)
            .padding(.vertical, 16)
            .background(Color.appPaper)
        }
    }

    private var modeControl: some View {
        HStack(spacing: 6) {
            modeButton(.now, systemImage: "clock.fill")
            modeButton(.later, systemImage: "calendar")
        }
        .padding(6)
        .background(
            Color(red: 231 / 255, green: 231 / 255, blue: 227 / 255),
            in: RoundedRectangle(cornerRadius: 18)
        )
    }

    private func modeButton(_ choice: ArrivalMode, systemImage: String) -> some View {
        Button {
            mode = choice
            if choice == .now {
                model.arrival = .now
            }
        } label: {
            Label(choice.rawValue, systemImage: systemImage)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(choice == mode ? Color.appInk : Color.secondary)
                .frame(maxWidth: .infinity, minHeight: 48)
                .background(
                    choice == mode ? Color.white : Color.clear,
                    in: RoundedRectangle(cornerRadius: 13)
                )
                .shadow(color: choice == mode ? Color.black.opacity(0.10) : .clear, radius: 4.5, y: 2)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(choice == mode ? .isSelected : [])
    }

    private var dateCard: some View {
        VStack(alignment: .leading, spacing: 17) {
            HStack {
                Text("Date")
                    .font(.body.weight(.bold))
                Spacer()
                Text(model.arrival, format: .dateTime.day().month(.abbreviated))
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Color.actionBlue)
            }

            dayChoices
        }
        .padding(18)
        .appCard()
    }

    @ViewBuilder
    private var dayChoices: some View {
        if dynamicTypeSize.isAccessibilitySize {
            ScrollView(.horizontal) {
                HStack(spacing: 7) {
                    ForEach(upcomingDays, id: \.self) { day in
                        dayButton(day)
                            .frame(minWidth: 72)
                    }
                }
            }
            .scrollIndicators(.hidden)
        } else {
            HStack(spacing: 7) {
                ForEach(upcomingDays, id: \.self) { day in
                    dayButton(day)
                }
            }
        }
    }

    private func dayButton(_ day: Date) -> some View {
        let isSelected = calendar.isDate(day, inSameDayAs: model.arrival)
        return Button {
            guard mode == .later else { return }
            let time = calendar.dateComponents([.hour, .minute], from: model.arrival)
            model.arrival = calendar.date(
                bySettingHour: time.hour ?? 12,
                minute: time.minute ?? 0,
                second: 0,
                of: day
            ) ?? day
        } label: {
            VStack(spacing: 7) {
                Text(day, format: .dateTime.weekday(.abbreviated))
                    .font(.caption2.weight(.bold))
                    .textCase(.uppercase)
                Text(day, format: .dateTime.day())
                    .font(.title3.bold())
            }
            .foregroundStyle(isSelected ? Color.white : Color.secondary)
            .frame(maxWidth: .infinity, minHeight: 79)
            .background(
                isSelected ? Color.actionBlue : Color(red: 244 / 255, green: 244 / 255, blue: 241 / 255),
                in: RoundedRectangle(cornerRadius: 15)
            )
            .shadow(color: isSelected ? Color.actionBlue.opacity(0.20) : .clear, radius: 8, y: 7)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(day.formatted(date: .complete, time: .omitted))
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    private var timeCard: some View {
        VStack(alignment: .leading, spacing: 13) {
            HStack {
                Text("Arrival time")
                    .font(.body.weight(.bold))
                Spacer()
                if mode == .now {
                    Text("Now")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(Color.actionBlue)
                }
            }

            DatePicker(
                "Arrival time",
                selection: $model.arrival,
                displayedComponents: .hourAndMinute
            )
            .labelsHidden()
            .datePickerStyle(.compact)
            .tint(.actionBlue)
            .disabled(mode == .now)
            .frame(maxWidth: .infinity)

            Label {
                Text(model.arrival, format: .dateTime.weekday(.wide).hour().minute())
            } icon: {
                Image(systemName: "checkmark.circle.fill")
            }
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(Color(red: 48 / 255, green: 52 / 255, blue: 58 / 255))
        }
        .padding(18)
        .appCard()
    }

    private var upcomingDays: [Date] {
        let today = calendar.startOfDay(for: Date())
        return (0..<5).compactMap { calendar.date(byAdding: .day, value: $0, to: today) }
    }
}

private enum ArrivalMode: String {
    case now = "Now"
    case later = "Later"
}
