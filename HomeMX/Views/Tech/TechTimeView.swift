import SwiftUI

struct TechTimeView: View {
    @State private var selectedPeriod = 0 // 0 = Today, 1 = Week, 2 = Full Log
    @State private var elapsedSeconds = 47 * 60
    @State private var isClockedIn = true
    @State private var showExportAlert = false
    private let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    // Demo time data: Robert Chen
    private let todayEntries: [DemoTimeEntry] = [
        DemoTimeEntry(property: "Sarah Mitchell", address: "4823 River Oaks Blvd", clockIn: "9:02 AM", clockOut: nil, duration: "47 min", isActive: true),
    ]

    private let weekEntries: [DemoWeekDay] = [
        DemoWeekDay(day: "Wed, Apr 30", hours: 6.5, properties: 3),
        DemoWeekDay(day: "Tue, Apr 29", hours: 7.0, properties: 4),
        DemoWeekDay(day: "Mon, Apr 28", hours: 5.5, properties: 2),
    ]

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                Picker("", selection: $selectedPeriod) {
                    Text("Today").tag(0)
                    Text("This Week").tag(1)
                    Text("Full Log").tag(2)
                }
                .pickerStyle(.segmented)
                .padding(.horizontal, 20)
                .padding(.vertical, 12)

                ScrollView {
                    switch selectedPeriod {
                    case 0: todayView
                    case 1: weekView
                    default: fullLogView
                    }
                }
            }
            .background(Color.hmTechBackground)
            .navigationTitle("Time")
            .navigationBarTitleDisplayMode(.large)
            .onReceive(timer) { _ in
                if isClockedIn {
                    elapsedSeconds += 1
                }
            }
            .alert("CSV Export", isPresented: $showExportAlert) {
                Button("OK", role: .cancel) { }
            } message: {
                Text("CSV export will be available in the live build. Your time data is recorded.")
            }
        }
    }

    private var elapsedTimeString: String {
        let mins = elapsedSeconds / 60
        let secs = elapsedSeconds % 60
        if mins >= 60 {
            return String(format: "%dh %02dm", mins / 60, mins % 60)
        }
        return String(format: "%dm %02ds", mins, secs)
    }

    // MARK: - Today

    private var todayView: some View {
        VStack(spacing: 16) {
            // Summary card
            HMCard {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Today")
                            .font(.hmCaption(13))
                            .foregroundStyle(Color.hmSecondaryText)
                        Text(elapsedTimeString)
                            .font(.hmScore(28))
                            .foregroundStyle(Color.hmNavy)
                    }

                    Spacer()

                    VStack(alignment: .trailing, spacing: 4) {
                        Text("Properties")
                            .font(.hmCaption(13))
                            .foregroundStyle(Color.hmSecondaryText)
                        Text("1 of 2")
                            .font(.hmBody(18))
                            .fontWeight(.semibold)
                            .foregroundStyle(Color.hmNavy)
                    }
                }
            }

            // Per-property breakdown
            ForEach(todayEntries) { entry in
                HMCard {
                    HStack(spacing: 14) {
                        // Active indicator
                        if entry.isActive {
                            Circle()
                                .fill(Color.hmScoreGreen)
                                .frame(width: 10, height: 10)
                        }

                        VStack(alignment: .leading, spacing: 4) {
                            Text(entry.property)
                                .font(.hmBody(15))
                                .fontWeight(.medium)
                                .foregroundStyle(Color.hmNavy)

                            Text(entry.address)
                                .font(.hmCaption(13))
                                .foregroundStyle(Color.hmSecondaryText)
                        }

                        Spacer()

                        VStack(alignment: .trailing, spacing: 4) {
                            Text(entry.clockIn)
                                .font(.hmBody(14))
                                .foregroundStyle(Color.hmNavy)

                            if let out = entry.clockOut {
                                Text("to \(out)")
                                    .font(.hmCaption(12))
                                    .foregroundStyle(Color.hmSecondaryText)
                            } else {
                                Text("In progress")
                                    .font(.hmCaption(12))
                                    .foregroundStyle(Color.hmScoreGreen)
                            }

                            Text(entry.duration)
                                .font(.hmBody(14))
                                .fontWeight(.semibold)
                                .foregroundStyle(Color.hmNavy)
                        }
                    }
                }
            }

            // Clock out button
            if isClockedIn {
                Button {
                    isClockedIn = false
                } label: {
                    Text("Clock Out")
                        .font(.hmBody(15))
                        .fontWeight(.medium)
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 13)
                        .background(Color.hmScoreRed)
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                }
            }

            // Gap flagging
            if todayEntries.count > 1 {
                HStack(spacing: 6) {
                    Image(systemName: "exclamationmark.triangle")
                        .font(.system(size: 12))
                        .foregroundStyle(Color.hmScoreAmber)
                    Text("15 min gap between properties")
                        .font(.hmCaption(12))
                        .foregroundStyle(Color.hmScoreAmber)
                }
            }
        }
        .padding(.horizontal, 20)
        .padding(.bottom, 100)
    }

    // MARK: - Week

    private var weekView: some View {
        VStack(spacing: 16) {
            // Week summary
            HMCard {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("This Week")
                            .font(.hmCaption(13))
                            .foregroundStyle(Color.hmSecondaryText)
                        Text("19.0 hours")
                            .font(.hmScore(28))
                            .foregroundStyle(Color.hmNavy)
                    }
                    Spacer()
                }
            }

            // Day-by-day
            ForEach(weekEntries, id: \.day) { day in
                HMCard {
                    HStack {
                        Text(day.day)
                            .font(.hmBody(15))
                            .foregroundStyle(Color.hmNavy)

                        Spacer()

                        Text("\(day.properties) properties")
                            .font(.hmCaption(13))
                            .foregroundStyle(Color.hmSecondaryText)

                        Text(String(format: "%.1fh", day.hours))
                            .font(.hmBody(15))
                            .fontWeight(.semibold)
                            .foregroundStyle(Color.hmNavy)
                            .frame(width: 50, alignment: .trailing)
                    }
                }
            }
        }
        .padding(.horizontal, 20)
        .padding(.bottom, 100)
    }

    // MARK: - Full Log

    private var fullLogView: some View {
        VStack(spacing: 16) {
            HMCard {
                VStack(spacing: 12) {
                    Text("Export time log as CSV for payroll processing.")
                        .font(.hmBody(14))
                        .foregroundStyle(Color.hmSecondaryText)
                        .multilineTextAlignment(.center)

                    Button {
                        showExportAlert = true
                    } label: {
                        HStack {
                            Image(systemName: "arrow.down.doc")
                            Text("Export CSV")
                        }
                        .font(.hmBody(15))
                        .fontWeight(.medium)
                        .foregroundStyle(Color.hmNavy)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 13)
                        .background(Color.hmNavy.opacity(0.08))
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                    }
                }
            }

            Text("Full log will show complete history of clock events with GPS coordinates.")
                .font(.hmCaption(13))
                .foregroundStyle(Color.hmSecondaryText)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 20)
        }
        .padding(.horizontal, 20)
        .padding(.bottom, 100)
    }
}

struct DemoTimeEntry: Identifiable {
    let id = UUID()
    let property: String
    let address: String
    let clockIn: String
    let clockOut: String?
    let duration: String
    let isActive: Bool
}

struct DemoWeekDay {
    let day: String
    let hours: Double
    let properties: Int
}
