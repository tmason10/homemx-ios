import SwiftUI

@main
struct HomeMXApp: App {
    @StateObject private var auth = AuthService()

    init() {
        configureNavigationBar()
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(auth)
        }
    }

    /// Brand the navigation bar globally — Georgia serif for that premium feel
    private func configureNavigationBar() {
        let largeTitleFont = UIFont(name: "Georgia-Bold", size: 34) ?? .systemFont(ofSize: 34, weight: .bold)
        let titleFont = UIFont(name: "Georgia-Bold", size: 17) ?? .systemFont(ofSize: 17, weight: .bold)
        let navyColor = UIColor(red: 0.1, green: 0.15, blue: 0.28, alpha: 1)

        let appearance = UINavigationBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = UIColor(red: 0.976, green: 0.973, blue: 0.965, alpha: 1) // hmBackground
        appearance.largeTitleTextAttributes = [.font: largeTitleFont, .foregroundColor: navyColor]
        appearance.titleTextAttributes = [.font: titleFont, .foregroundColor: navyColor]
        appearance.shadowColor = .clear

        UINavigationBar.appearance().standardAppearance = appearance
        UINavigationBar.appearance().scrollEdgeAppearance = appearance
        UINavigationBar.appearance().compactAppearance = appearance
        UINavigationBar.appearance().tintColor = navyColor

        // Tab bar — clean white with subtle shadow
        let tabAppearance = UITabBarAppearance()
        tabAppearance.configureWithOpaqueBackground()
        tabAppearance.backgroundColor = UIColor.white
        tabAppearance.shadowColor = UIColor(white: 0, alpha: 0.06)
        UITabBar.appearance().standardAppearance = tabAppearance
        UITabBar.appearance().scrollEdgeAppearance = tabAppearance

        // Segmented control — navy tint
        UISegmentedControl.appearance().selectedSegmentTintColor = navyColor
        UISegmentedControl.appearance().setTitleTextAttributes([.foregroundColor: UIColor.white], for: .selected)
        UISegmentedControl.appearance().setTitleTextAttributes([.foregroundColor: navyColor], for: .normal)
    }
}

// Routing: App Opens → Guest Experience (no login)
// "I'm already a member" → Auth → Role-based routing
// Magic link from email → Auth → Member Dashboard
struct RootView: View {
    @EnvironmentObject var auth: AuthService

    var body: some View {
        ZStack {
            Group {
                if !auth.isAuthenticated {
                    // NO login wall — opens directly into Guest Experience
                    GuestFlowView()
                } else {
                    switch auth.userRole {
                    case .member:
                        MemberTabView()
                    case .technician:
                        TechTabView()
                    case .admin:
                        AdminPlaceholderView()
                    }
                }
            }
            .animation(.easeInOut(duration: 0.4), value: auth.isAuthenticated)
            .animation(.easeInOut(duration: 0.4), value: auth.testModeRole)

            // Floating role switcher — always visible
            VStack {
                Spacer()
                HStack {
                    Button {
                        auth.cycleTestRole()
                    } label: {
                        Text(auth.testModeLabel)
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundStyle(.white)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 8)
                            .background(Color.black.opacity(0.75))
                            .clipShape(Capsule())
                    }
                    .padding(.leading, 16)
                    .padding(.bottom, 16)

                    Spacer()
                }
            }
        }
    }
}

struct AdminPlaceholderView: View {
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "desktopcomputer")
                .font(.system(size: 48))
                .foregroundStyle(Color.hmNavy)
            Text("Admin dashboard is web-only.")
                .font(.hmHeading(20))
                .foregroundStyle(Color.hmNavy)
            Text("Visit homemx.com/admin")
                .font(.hmBody(16))
                .foregroundStyle(Color.hmSecondaryText)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.hmBackground)
    }
}

struct LaunchScreen: View {
    @State private var visible = false

    var body: some View {
        ZStack {
            Color(red: 0.04, green: 0.03, blue: 0.12).ignoresSafeArea()

            // Brand atmospheric glow
            RadialGradient(
                colors: [
                    Color(red: 0.15, green: 0.12, blue: 0.35).opacity(0.5),
                    Color(red: 0.04, green: 0.03, blue: 0.12)
                ],
                center: .top,
                startRadius: 80,
                endRadius: 500
            )
            .ignoresSafeArea()

            VStack(spacing: 24) {
                HMLogo(style: .light)
                    .scaleEffect(visible ? 1.0 : 0.92)
                    .opacity(visible ? 1.0 : 0.0)

                ProgressView()
                    .tint(.white.opacity(0.5))
                    .scaleEffect(0.9)
                    .opacity(visible ? 1.0 : 0.0)
            }
        }
        .onAppear {
            withAnimation(.easeOut(duration: 0.6)) {
                visible = true
            }
        }
    }
}
