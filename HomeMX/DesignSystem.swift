import SwiftUI

// MARK: - Color Palette
// Design philosophy: "Private members club, not home maintenance tracker"
// Calm. Premium. Trustworthy.

extension Color {
    // Brand
    static let hmNavy = Color(red: 0.1, green: 0.15, blue: 0.28)        // Deep navy primary
    static let hmCream = Color(red: 0.98, green: 0.97, blue: 0.94)       // Warm white/cream accent
    static let hmBackground = Color(red: 0.976, green: 0.973, blue: 0.965) // #F9F8F6 near-white
    static let hmTechBackground = Color(red: 0.96, green: 0.95, blue: 0.93) // Warmer neutral for tech

    // Score colors
    static let hmScoreGreen = Color(red: 0.176, green: 0.494, blue: 0.275)  // #2D7D46
    static let hmScoreAmber = Color(red: 0.757, green: 0.463, blue: 0.141)  // #C17A24
    static let hmScoreRed = Color(red: 0.690, green: 0.227, blue: 0.180)    // #B03A2E

    // Utility
    static let hmCardBackground = Color.white
    static let hmSecondaryText = Color(red: 0.45, green: 0.45, blue: 0.48)
    static let hmDivider = Color(red: 0.9, green: 0.89, blue: 0.87)

    static func scoreColor(for score: Int) -> Color {
        switch score {
        case 75...100: return .hmScoreGreen
        case 50...74: return .hmScoreAmber
        default: return .hmScoreRed
        }
    }

    static func scoreLabel(for score: Int) -> String {
        switch score {
        case 85...100: return "Excellent"
        case 75...84: return "Good"
        case 50...74: return "Needs Attention"
        default: return "Action Required"
        }
    }
}

// MARK: - Typography
// Headings: Serif (Georgia) for trust and permanence
// Body: SF Pro (system default)
// Numbers/scores: Bold, large, confident

extension Font {
    static func hmHeading(_ size: CGFloat) -> Font {
        .custom("Georgia-Bold", size: size)
    }

    static func hmSubheading(_ size: CGFloat) -> Font {
        .custom("Georgia", size: size)
    }

    static func hmBody(_ size: CGFloat = 16) -> Font {
        .system(size: size)
    }

    static func hmScore(_ size: CGFloat = 48) -> Font {
        .system(size: size, weight: .bold, design: .rounded)
    }

    static func hmCaption(_ size: CGFloat = 13) -> Font {
        .system(size: size, weight: .medium)
    }
}

// MARK: - Reusable Components

struct HMCard<Content: View>: View {
    let content: Content

    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    var body: some View {
        content
            .padding(20)
            .background(Color.hmCardBackground)
            .clipShape(RoundedRectangle(cornerRadius: 16))
            .shadow(color: .black.opacity(0.04), radius: 8, y: 4)
    }
}

struct HMPrimaryButton: View {
    let title: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.hmBody(17))
                .fontWeight(.semibold)
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .frame(minHeight: 44) // Accessibility: 44pt minimum
                .padding(.vertical, 16)
                .background(Color.hmNavy)
                .clipShape(RoundedRectangle(cornerRadius: 12))
                .shadow(color: Color.hmNavy.opacity(0.2), radius: 6, y: 3)
        }
        .accessibilityAddTraits(.isButton)
    }
}

struct HMSecondaryButton: View {
    let title: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.hmBody(16))
                .fontWeight(.medium)
                .foregroundStyle(Color.hmNavy)
                .frame(maxWidth: .infinity)
                .frame(minHeight: 44)
                .padding(.vertical, 14)
                .background(Color.hmNavy.opacity(0.06))
                .clipShape(RoundedRectangle(cornerRadius: 12))
        }
        .accessibilityAddTraits(.isButton)
    }
}

// MARK: - Score Gauge
// "Elegant, luxury car dashboard aesthetic" per spec

struct ScoreGauge: View {
    let score: Int
    let size: CGFloat
    @State private var animatedProgress: CGFloat = 0

    private var scoreColor: Color { Color.scoreColor(for: score) }

    var body: some View {
        ZStack {
            // Outer subtle shadow ring
            Circle()
                .stroke(Color.hmDivider.opacity(0.5), lineWidth: size * 0.03)
                .frame(width: size * 0.95, height: size * 0.95)

            // Background track — fine, elegant
            Circle()
                .stroke(Color.hmDivider.opacity(0.3), lineWidth: size * 0.06)

            // Score arc with gradient
            Circle()
                .trim(from: 0, to: animatedProgress)
                .stroke(
                    AngularGradient(
                        colors: [scoreColor.opacity(0.4), scoreColor],
                        center: .center,
                        startAngle: .degrees(-90),
                        endAngle: .degrees(-90 + 360 * Double(animatedProgress))
                    ),
                    style: StrokeStyle(lineWidth: size * 0.06, lineCap: .round)
                )
                .rotationEffect(.degrees(-90))

            // Glow effect
            Circle()
                .trim(from: max(0, animatedProgress - 0.02), to: animatedProgress)
                .stroke(scoreColor.opacity(0.6), lineWidth: size * 0.12)
                .blur(radius: size * 0.04)
                .rotationEffect(.degrees(-90))

            // Score display
            VStack(spacing: size * 0.02) {
                Text("\(score)")
                    .font(.system(size: size * 0.32, weight: .bold, design: .rounded))
                    .foregroundStyle(scoreColor)
                    .contentTransition(.numericText())

                Text(Color.scoreLabel(for: score))
                    .font(.custom("Georgia", size: size * 0.085))
                    .foregroundStyle(Color.hmSecondaryText)
            }
        }
        .frame(width: size, height: size)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Home health score: \(score) out of 100, \(Color.scoreLabel(for: score))")
        .onAppear {
            withAnimation(.easeOut(duration: 1.4)) {
                animatedProgress = CGFloat(score) / 100.0
            }
        }
    }
}

// MARK: - Risk Card (for quiz results)

struct RiskCard: View {
    let systemName: String
    let riskLevel: String
    let explanation: String

    var riskColor: Color {
        switch riskLevel.lowercased() {
        case "high": return .hmScoreRed
        case "moderate": return .hmScoreAmber
        default: return .hmScoreGreen
        }
    }

    var body: some View {
        HStack(spacing: 14) {
            Circle()
                .fill(riskColor.opacity(0.15))
                .frame(width: 44, height: 44)
                .overlay(
                    Image(systemName: systemIcon)
                        .foregroundStyle(riskColor)
                        .font(.system(size: 18))
                )

            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(systemName)
                        .font(.hmBody(15))
                        .fontWeight(.semibold)

                    Spacer()

                    Text(riskLevel)
                        .font(.hmCaption(12))
                        .foregroundStyle(riskColor)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 3)
                        .background(riskColor.opacity(0.1))
                        .clipShape(Capsule())
                }

                Text(explanation)
                    .font(.hmBody(13))
                    .foregroundStyle(Color.hmSecondaryText)
                    .lineLimit(2)
            }
        }
        .padding(16)
        .background(Color.hmCardBackground)
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(riskColor.opacity(0.2), lineWidth: 1)
        )
    }

    private var systemIcon: String {
        switch systemName.lowercased() {
        case "hvac": return "thermometer.medium"
        case "plumbing": return "drop.fill"
        case "electrical": return "bolt.fill"
        case "roof": return "house.fill"
        case "exterior": return "building.2.fill"
        case "interior": return "sofa.fill"
        case "appliances": return "washer.fill"
        case "security": return "lock.shield.fill"
        case "foundation": return "square.stack.3d.up.fill"
        case "landscaping": return "leaf.fill"
        default: return "wrench.fill"
        }
    }
}
