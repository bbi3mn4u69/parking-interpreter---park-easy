import SwiftUI

struct ArrivalScreen: View {
    @Bindable var model: ParkingFlowModel
    @State private var mode = ArrivalMode.now
    @State private var isTimePickerPresented = false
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
        .sheet(isPresented: $isTimePickerPresented) {
            timePickerSheet
        }
    }

    private var modeControl: some View {
        HStack(spacing: 6) {
            modeButton(.now, icon: .clock)
            modeButton(.later, icon: .calendar)
        }
        .padding(6)
        .background(
            Color(red: 231 / 255, green: 231 / 255, blue: 227 / 255),
            in: RoundedRectangle(cornerRadius: 18)
        )
    }

    private func modeButton(_ choice: ArrivalMode, icon: TablerIconName) -> some View {
        Button {
            mode = choice
            if choice == .now {
                model.arrival = .now
            }
        } label: {
            HStack(spacing: 8) {
                TablerIcon(name: icon)
                    .foregroundStyle(Color.actionBlue)
                    .frame(width: 19, height: 19)
                Text(choice.rawValue)
            }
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
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                Text("Arrival time")
                    .font(.body.weight(.bold))
                Spacer()
                Text(mode.rawValue)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Color.actionBlue)
            }

            HStack(spacing: 9) {
                timeNumberButton(hourText, component: "hour")

                Text(":")
                    .font(.title.bold())
                    .foregroundStyle(Color.appInk)
                    .accessibilityHidden(true)

                timeNumberButton(minuteText, component: "minute")

                meridiemControl
            }
            .frame(maxWidth: .infinity)
            .padding(.top, 15)
            .padding(.bottom, 8)

            Label {
                Text(model.arrival, format: .dateTime.weekday(.wide).hour().minute())
            } icon: {
                TablerIcon(name: .circleCheck)
                    .foregroundStyle(Color.actionBlue)
                    .frame(width: 18, height: 18)
            }
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(Color(red: 48 / 255, green: 52 / 255, blue: 58 / 255))
            .frame(maxWidth: .infinity)
            .padding(.top, 13)
            .accessibilityElement(children: .combine)
        }
        .padding(18)
        .appCard()
    }

    private func timeNumberButton(_ value: String, component: String) -> some View {
        Button {
            guard mode == .later else { return }
            isTimePickerPresented = true
        } label: {
            Text(value)
                .font(.system(.title, design: .rounded, weight: .bold))
                .tracking(-0.75)
                .foregroundStyle(Color(red: 22 / 255, green: 75 / 255, blue: 175 / 255))
                .frame(minWidth: 76)
                .padding(.horizontal, 10)
                .padding(.vertical, 12)
                .background(Color.blueSoft, in: RoundedRectangle(cornerRadius: 14))
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Arrival \(component)")
        .accessibilityValue(value)
        .accessibilityHint(mode == .later ? "Opens the time picker" : "Select Later to change the arrival time")
    }

    private var meridiemControl: some View {
        VStack(spacing: 0) {
            meridiemButton(.am)
            meridiemButton(.pm)
        }
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 11))
        .overlay {
            RoundedRectangle(cornerRadius: 11)
                .stroke(Color(red: 216 / 255, green: 217 / 255, blue: 215 / 255), lineWidth: 1)
        }
        .accessibilityElement(children: .contain)
    }

    private func meridiemButton(_ period: Meridiem) -> some View {
        let isSelected = currentMeridiem == period

        return Button {
            guard mode == .later else { return }
            setMeridiem(period)
        } label: {
            Text(period.rawValue)
                .font(.caption.weight(.bold))
                .foregroundStyle(isSelected ? Color.white : Color(red: 103 / 255, green: 108 / 255, blue: 115 / 255))
                .frame(minWidth: 42)
                .padding(.horizontal, 10)
                .padding(.vertical, 7)
                .background(isSelected ? Color.actionBlue : Color.white)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(period.accessibilityLabel)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
        .accessibilityHint(mode == .later ? "Sets the arrival time period" : "Select Later to change the arrival time")
    }

    private var timePickerSheet: some View {
        NavigationStack {
            DatePicker(
                "Arrival time",
                selection: $model.arrival,
                displayedComponents: .hourAndMinute
            )
            .labelsHidden()
            .datePickerStyle(.wheel)
            .tint(.actionBlue)
            .padding(.horizontal, 24)
            .navigationTitle("Arrival time")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") {
                        isTimePickerPresented = false
                    }
                }
            }
        }
        .presentationDetents([.height(300)])
    }

    private var hourText: String {
        model.arrival.formatted(.dateTime.hour(.defaultDigits(amPM: .omitted)))
    }

    private var minuteText: String {
        model.arrival.formatted(.dateTime.minute(.twoDigits))
    }

    private var currentMeridiem: Meridiem {
        calendar.component(.hour, from: model.arrival) < 12 ? .am : .pm
    }

    private func setMeridiem(_ period: Meridiem) {
        let currentHour = calendar.component(.hour, from: model.arrival)
        let hour: Int

        switch period {
        case .am:
            hour = currentHour >= 12 ? currentHour - 12 : currentHour
        case .pm:
            hour = currentHour < 12 ? currentHour + 12 : currentHour
        }

        model.arrival = calendar.date(bySetting: .hour, value: hour, of: model.arrival) ?? model.arrival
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

private enum Meridiem: String {
    case am = "AM"
    case pm = "PM"

    var accessibilityLabel: String {
        switch self {
        case .am: "A M"
        case .pm: "P M"
        }
    }
}
