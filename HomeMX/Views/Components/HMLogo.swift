import SwiftUI

/// HOME Mx brand logo — matches the app icon treatment.
/// Deep navy wordmark with warm gold accent line.
struct HMLogo: View {
    let style: LogoStyle

    enum LogoStyle {
        case light    // White text, for dark backgrounds
        case dark     // Navy text, for light backgrounds
        case icon     // Compact icon-only version
    }

    var homeColor: Color {
        style == .light ? .white : Color(red: 0.08, green: 0.08, blue: 0.08) // White on dark, near-black on light
    }

    /// The Mx vertical gradient — red top → blue/purple middle → white bottom (brand gradient)
    private var mxGradient: LinearGradient {
        LinearGradient(
            colors: [
                Color(red: 0.75, green: 0.12, blue: 0.15),  // Red
                Color(red: 0.55, green: 0.10, blue: 0.30),  // Red-purple
                Color(red: 0.30, green: 0.15, blue: 0.60),  // Purple
                Color(red: 0.25, green: 0.20, blue: 0.70),  // Blue-purple
                Color(red: 0.55, green: 0.50, blue: 0.75),  // Lavender
                Color(red: 0.85, green: 0.82, blue: 0.88),  // Near-white
            ],
            startPoint: .top,
            endPoint: .bottom
        )
    }

    var body: some View {
        switch style {
        case .icon:
            iconVersion
        default:
            fullVersion
        }
    }

    private var fullVersion: some View {
        HStack(alignment: .firstTextBaseline, spacing: 0) {
            Text("HOME")
                .font(.custom("Georgia-Bold", size: 32))
                .foregroundStyle(homeColor)

            Text("M")
                .font(.custom("Georgia-Bold", size: 46))
                .foregroundStyle(mxGradient)
            + Text("x")
                .font(.custom("Georgia-Bold", size: 36))
                .foregroundStyle(mxGradient)
        }
    }

    private var iconVersion: some View {
        HStack(alignment: .firstTextBaseline, spacing: 0) {
            Text("HOME")
                .font(.custom("Georgia-Bold", size: 14))
                .foregroundStyle(homeColor)

            Text("M")
                .font(.custom("Georgia-Bold", size: 20))
                .foregroundStyle(mxGradient)
            + Text("x")
                .font(.custom("Georgia-Bold", size: 16))
                .foregroundStyle(mxGradient)
        }
    }
}

/// Tagline component
struct HMTagline: View {
    let style: HMLogo.LogoStyle

    var body: some View {
        Text("Home Maintenance for Life")
            .font(.custom("Georgia", size: 15))
            .italic()
            .foregroundStyle(
                style == .light ? .white.opacity(0.6) : Color.hmSecondaryText
            )
            .tracking(0.5)
    }
}

#Preview {
    VStack(spacing: 40) {
        ZStack {
            Color.black
            VStack(spacing: 16) {
                HMLogo(style: .light)
                HMTagline(style: .light)
            }
        }
        .frame(height: 200)
        .clipShape(RoundedRectangle(cornerRadius: 16))

        VStack(spacing: 16) {
            HMLogo(style: .dark)
            HMTagline(style: .dark)
        }

        HMLogo(style: .icon)
    }
    .padding()
}
