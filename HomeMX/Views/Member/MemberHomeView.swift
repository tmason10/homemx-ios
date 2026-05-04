import SwiftUI

struct MemberHomeView: View {
    @EnvironmentObject var auth: AuthService
    @State private var showServiceRequest = false
    @State private var showScoreInfo = false

    // Demo data per spec: Sarah Mitchell
    private let healthScore = 84
    private let lastUpdated = "April 15, 2026"
    private let nextVisitDate = "June 12, 2026"
    private let nextVisitType = "Quarterly"
    private let crewMembers = ["Robert", "Alex"]
    private let lastReportScore = 81
    private let lastReportDate = "January 18, 2026"
    private let lastReportSummary = "All systems nominal. Minor exterior paint touch-up recommended."

    private var greeting: String {
        let hour = Calendar.current.component(.hour, from: Date())
        let name = auth.currentUser?.firstName ?? "Homeowner"
        switch hour {
        case 5..<12: return "Good morning, \(name)."
        case 12..<17: return "Good afternoon, \(name)."
        default: return "Good evening, \(name)."
        }
    }

    var body: some View {
        NavigationStack {
        ScrollView {
            VStack(spacing: 0) {
                // Hero section — property photo with greeting overlay
                ZStack {
                    // Property photo placeholder — full bleed
                    ZStack {
                        Color(red: 0.06, green: 0.05, blue: 0.16)

                        // Brand atmospheric glow
                        RadialGradient(
                            colors: [
                                Color(red: 0.18, green: 0.14, blue: 0.38).opacity(0.6),
                                Color(red: 0.06, green: 0.05, blue: 0.16)
                            ],
                            center: .topTrailing,
                            startRadius: 50,
                            endRadius: 400
                        )

                        // "Your home photo here" placeholder
                        VStack(spacing: 6) {
                            Image(systemName: "camera.fill")
                                .font(.system(size: 24))
                                .foregroundStyle(.white.opacity(0.1))
                            Text("Property photo will display here")
                                .font(.system(size: 12))
                                .foregroundStyle(.white)
                        }
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                    }
                    .frame(height: 240)

                    // Content overlay
                    VStack {
                        // Top bar: logo + tier badge
                        HStack {
                            HMLogo(style: .icon)
                                .opacity(0.6)

                            Spacer()

                            HStack(spacing: 5) {
                                Image(systemName: "star.fill")
                                    .font(.system(size: 9))
                                Text("MEMBER")
                                    .font(.system(size: 11, weight: .semibold))
                                    .tracking(1)
                            }
                            .foregroundStyle(.white.opacity(0.8))
                            .padding(.horizontal, 12)
                            .padding(.vertical, 5)
                            .background(.white.opacity(0.15))
                            .clipShape(Capsule())
                        }
                        .padding(.horizontal, 20)
                        .padding(.top, 16)

                        Spacer()

                        // Bottom left: greeting + address hint
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(greeting)
                                    .font(.hmHeading(26))
                                    .foregroundStyle(.white)

                                Text("4823 River Oaks Blvd")
                                    .font(.hmBody(14))
                                    .foregroundStyle(.white.opacity(0.5))
                            }
                            Spacer()
                        }
                        .padding(.horizontal, 24)
                        .padding(.bottom, 24)
                    }
                    .frame(height: 240)
                }

                // Brand gradient divider
                Rectangle()
                    .fill(
                        LinearGradient(
                            colors: [
                                Color(red: 0.20, green: 0.15, blue: 0.55),
                                Color(red: 0.55, green: 0.35, blue: 0.55),
                                Color(red: 0.85, green: 0.72, blue: 0.80),
                            ],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .frame(height: 2)

                VStack(spacing: 20) {
                    // Health Score Card
                    HMCard {
                        VStack(spacing: 16) {
                            HStack {
                                Text("Home Health Score")
                                    .font(.hmSubheading(17))
                                    .foregroundStyle(Color.hmNavy)

                                Spacer()

                                Button {
                                    showScoreInfo.toggle()
                                } label: {
                                    Image(systemName: "info.circle")
                                        .font(.system(size: 16))
                                        .foregroundStyle(Color.hmSecondaryText)
                                }
                                .popover(isPresented: $showScoreInfo) {
                                    Text("Your score is updated after each quarterly visit. It reflects the condition of all 10 major home systems.")
                                        .font(.hmBody(14))
                                        .padding()
                                        .frame(maxWidth: 280)
                                        .presentationCompactAdaptation(.popover)
                                }
                                .accessibilityLabel("Your score is updated after each quarterly visit")
                            }

                            ScoreGauge(score: healthScore, size: 160)

                            Text("Last updated \(lastUpdated)")
                                .font(.hmCaption(12))
                                .foregroundStyle(Color.hmSecondaryText)
                        }
                    }

                    // Next Visit Card
                    HMCard {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Next Visit")
                                .font(.hmSubheading(17))
                                .foregroundStyle(Color.hmNavy)

                            HStack(spacing: 16) {
                                // Calendar icon
                                VStack(spacing: 2) {
                                    Text("JUN")
                                        .font(.hmCaption(11))
                                        .foregroundStyle(Color.hmScoreRed)
                                    Text("12")
                                        .font(.hmScore(28))
                                        .foregroundStyle(Color.hmNavy)
                                }
                                .frame(width: 56, height: 56)
                                .background(Color.hmBackground)
                                .clipShape(RoundedRectangle(cornerRadius: 10))

                                VStack(alignment: .leading, spacing: 4) {
                                    Text(nextVisitDate)
                                        .font(.hmBody(16))
                                        .fontWeight(.medium)
                                        .foregroundStyle(Color.hmNavy)

                                    Text("\(nextVisitType) visit with \(crewMembers.joined(separator: " & "))")
                                        .font(.hmBody(14))
                                        .foregroundStyle(Color.hmSecondaryText)
                                }
                            }

                            Button {
                                showServiceRequest = true
                            } label: {
                                HStack {
                                    Image(systemName: "exclamationmark.bubble")
                                        .font(.system(size: 14))
                                    Text("Something needs attention?")
                                        .font(.hmBody(14))
                                        .fontWeight(.medium)
                                }
                                .foregroundStyle(Color.hmNavy)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 12)
                                .background(Color.hmNavy.opacity(0.06))
                                .clipShape(RoundedRectangle(cornerRadius: 10))
                            }
                        }
                    }

                    // Most Recent Report Card (preview)
                    NavigationLink {
                        ReportCardDetailView(visitDate: lastReportDate, score: lastReportScore)
                    } label: {
                        HMCard {
                            VStack(alignment: .leading, spacing: 12) {
                                HStack {
                                    Text("Latest Report")
                                        .font(.hmSubheading(17))
                                        .foregroundStyle(Color.hmNavy)
                                    Spacer()
                                    Image(systemName: "chevron.right")
                                        .font(.system(size: 14))
                                        .foregroundStyle(Color.hmSecondaryText)
                                }

                                HStack(spacing: 16) {
                                    // Mini score
                                    ZStack {
                                        Circle()
                                            .stroke(Color.scoreColor(for: lastReportScore).opacity(0.2), lineWidth: 4)
                                        Circle()
                                            .trim(from: 0, to: CGFloat(lastReportScore) / 100)
                                            .stroke(Color.scoreColor(for: lastReportScore), style: StrokeStyle(lineWidth: 4, lineCap: .round))
                                            .rotationEffect(.degrees(-90))
                                        Text("\(lastReportScore)")
                                            .font(.hmScore(18))
                                            .foregroundStyle(Color.scoreColor(for: lastReportScore))
                                    }
                                    .frame(width: 48, height: 48)

                                    VStack(alignment: .leading, spacing: 4) {
                                        Text(lastReportDate)
                                            .font(.hmBody(14))
                                            .fontWeight(.medium)
                                            .foregroundStyle(Color.hmNavy)

                                        Text(lastReportSummary)
                                            .font(.hmBody(13))
                                            .foregroundStyle(Color.hmSecondaryText)
                                            .lineLimit(2)
                                    }
                                }
                            }
                        }
                    }
                    .buttonStyle(.plain)
                }
                .padding(.horizontal, 20)
                .padding(.top, 20)
                .padding(.bottom, 120) // Room for floating button
            }
        }
        .background(Color.hmBackground)
        }
        .sheet(isPresented: $showServiceRequest) {
            ServiceRequestFlowView()
        }
    }
}
