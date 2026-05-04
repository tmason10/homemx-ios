import SwiftUI

enum GuestScreen {
    case welcome
    case nameCapture
    case quiz
    case results
    case booking
}

// MARK: - How It Works Modal

struct HowItWorksSheet: View {
    @Environment(\.dismiss) var dismiss
    let onBook: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            // Close button
            HStack {
                Spacer()
                Button { dismiss() } label: {
                    Image(systemName: "xmark")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(Color.hmNavy)
                        .frame(width: 32, height: 32)
                        .background(Color.hmNavy.opacity(0.08))
                        .clipShape(Circle())
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 16)

            ScrollView {
                VStack(spacing: 32) {
                    Text("How HOME Mx Works")
                        .font(.custom("Georgia-Bold", size: 24))
                        .foregroundStyle(Color.hmNavy)
                        .padding(.top, 8)

                    // Step 1
                    howItWorksStep(
                        number: "1",
                        title: "Assess",
                        description: "We visit your home and evaluate all 10 major systems — HVAC, plumbing, electrical, roof, and more. You get a scored report card."
                    )

                    // Step 2
                    howItWorksStep(
                        number: "2",
                        title: "Maintain",
                        description: "Every quarter, our crew returns to service, inspect, and monitor your home. Small problems get fixed before they become expensive."
                    )

                    // Step 3
                    howItWorksStep(
                        number: "3",
                        title: "Stay Informed",
                        description: "After every visit, you receive a photo-documented report card with scores, notes, and recommendations — all in your app."
                    )

                    HMPrimaryButton(title: "Book a Free Home Assessment") {
                        dismiss()
                        onBook()
                    }
                    .padding(.horizontal, 12)
                    .padding(.bottom, 40)
                }
                .padding(.horizontal, 24)
            }
        }
        .background(Color(red: 0.976, green: 0.973, blue: 0.965))
    }

    private func howItWorksStep(number: String, title: String, description: String) -> some View {
        HStack(alignment: .top, spacing: 16) {
            Text(number)
                .font(.custom("Georgia-Bold", size: 20))
                .foregroundStyle(.white)
                .frame(width: 36, height: 36)
                .background(Color.hmNavy)
                .clipShape(Circle())

            VStack(alignment: .leading, spacing: 6) {
                Text(title)
                    .font(.custom("Georgia-Bold", size: 18))
                    .foregroundStyle(Color.hmNavy)
                Text(description)
                    .font(.hmBody(15))
                    .foregroundStyle(Color.hmSecondaryText)
            }
        }
    }
}

struct GuestFlowView: View {
    @EnvironmentObject var auth: AuthService
    @State private var screen: GuestScreen = .welcome
    @State private var showMemberLogin = false
    @State private var showHowItWorks = false

    // Lead capture data
    @State private var guestName = ""
    @State private var guestEmail = ""
    @State private var quizAnswers: [Int: String] = [:]
    @State private var guestScore = 0
    @State private var riskAreas: [RiskArea] = []

    var body: some View {
        ZStack {
            Color.hmBackground.ignoresSafeArea()

            switch screen {
            case .welcome:
                WelcomeView(
                    onStart: { screen = .nameCapture },
                    onSignIn: { showMemberLogin = true },
                    onHowItWorks: { showHowItWorks = true }
                )
                .transition(.opacity)

            case .nameCapture:
                NameCaptureView(
                    name: $guestName,
                    email: $guestEmail,
                    onContinue: { screen = .quiz }
                )
                .transition(.move(edge: .trailing))

            case .quiz:
                QuizView(
                    answers: $quizAnswers,
                    onComplete: { calculateScore(); screen = .results },
                    onBack: { screen = .nameCapture }
                )
                .transition(.move(edge: .trailing))

            case .results:
                ScoreResultsView(
                    score: guestScore,
                    riskAreas: riskAreas,
                    guestName: guestName,
                    onBook: { screen = .booking },
                    onLearnMore: { showHowItWorks = true }
                )
                .transition(.move(edge: .trailing))

            case .booking:
                BookingView(
                    guestName: guestName,
                    guestEmail: guestEmail,
                    onSubmit: { },
                    onBack: { screen = .results }
                )
                .transition(.move(edge: .trailing))
            }
        }
        .animation(.easeInOut(duration: 0.35), value: screen)
        .sheet(isPresented: $showMemberLogin) {
            MemberLoginView()
                .environmentObject(auth)
        }
        .sheet(isPresented: $showHowItWorks) {
            HowItWorksSheet(onBook: { screen = .nameCapture })
        }
    }

    private func calculateScore() {
        // Weighted scoring algorithm per spec
        var score = 100
        var risks: [RiskArea] = []

        // Q2: Home age
        if let age = quizAnswers[2] {
            switch age {
            case "30+ years": score -= 20; risks.append(RiskArea(system: "Foundation", riskLevel: "High", explanation: "Older homes often have settling and structural concerns"))
            case "15-30 years": score -= 10
            case "5-15 years": score -= 5
            default: break
            }
        }

        // Q3: HVAC service
        if let hvac = quizAnswers[3] {
            switch hvac {
            case "3+ years", "Don't know": score -= 15; risks.append(RiskArea(system: "HVAC", riskLevel: "High", explanation: "HVAC systems need annual service to maintain efficiency and prevent breakdowns"))
            case "1-3 years": score -= 8; risks.append(RiskArea(system: "HVAC", riskLevel: "Moderate", explanation: "Your HVAC may be due for a professional check-up"))
            default: break
            }
        }

        // Q4: Roof inspection
        if let roof = quizAnswers[4] {
            switch roof {
            case "3+ years", "Don't know": score -= 15; risks.append(RiskArea(system: "Roof", riskLevel: "High", explanation: "Undetected roof issues can lead to costly water damage"))
            case "1-3 years": score -= 8; risks.append(RiskArea(system: "Roof", riskLevel: "Moderate", explanation: "Consider scheduling a professional roof inspection"))
            default: break
            }
        }

        // Q5: Plumbing concerns
        if let plumbing = quizAnswers[5] {
            if plumbing == "Yes" { score -= 12; risks.append(RiskArea(system: "Plumbing", riskLevel: "High", explanation: "Known plumbing issues can worsen quickly without attention")) }
            else if plumbing == "Not sure" { score -= 6; risks.append(RiskArea(system: "Plumbing", riskLevel: "Moderate", explanation: "An inspection could identify hidden plumbing concerns")) }
        }

        // Q6: Pool
        if quizAnswers[6] == "Yes" { score -= 3 } // More systems to maintain

        // Q7: Septic
        if quizAnswers[7] == "Yes" { score -= 3 }

        // Q9: Ownership duration
        if let ownership = quizAnswers[9] {
            if ownership == "10+ years" { score -= 5 }
        }

        // Q10: Confidence level
        if let confidence = quizAnswers[10] {
            switch confidence {
            case "Not very confident": score -= 8
            case "I honestly don't know": score -= 12
            default: break
            }
        }

        guestScore = max(0, min(100, score))

        // Sort risks by severity, take top 3
        let order = ["High": 0, "Moderate": 1, "Low": 2]
        riskAreas = Array(risks.sorted { (order[$0.riskLevel] ?? 3) < (order[$1.riskLevel] ?? 3) }.prefix(3))
    }
}

// MARK: - Welcome / Landing (Screen 1)

struct WelcomeView: View {
    let onStart: () -> Void
    let onSignIn: () -> Void
    let onHowItWorks: () -> Void

    @State private var logoVisible = false
    @State private var ctaVisible = false

    var body: some View {
        GeometryReader { geo in
            ZStack {
                // Full-screen premium background
                ZStack {
                    Color(red: 0.04, green: 0.03, blue: 0.12).ignoresSafeArea()

                    RadialGradient(
                        colors: [
                            Color(red: 0.15, green: 0.12, blue: 0.35).opacity(0.7),
                            Color(red: 0.04, green: 0.03, blue: 0.12)
                        ],
                        center: .top,
                        startRadius: 100,
                        endRadius: 600
                    )
                    .ignoresSafeArea()

                    RadialGradient(
                        colors: [
                            Color(red: 0.35, green: 0.18, blue: 0.40).opacity(0.12),
                            .clear
                        ],
                        center: .bottomTrailing,
                        startRadius: 50,
                        endRadius: 400
                    )
                    .ignoresSafeArea()
                }

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 0) {
                        Spacer(minLength: geo.size.height * 0.08)

                        // Brand logo + tagline in top ~45%
                        VStack(spacing: 20) {
                            HMLogo(style: .light)
                                .scaleEffect(logoVisible ? 1.0 : 0.9)
                                .opacity(logoVisible ? 1.0 : 0.0)

                            HMTagline(style: .light)
                                .opacity(logoVisible ? 1.0 : 0.0)
                        }

                        // Serif headline
                        Text("Your home, professionally maintained.\nSo you never have to think about it.")
                            .font(.custom("Georgia-Bold", size: 22))
                            .foregroundStyle(.white)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 32)
                            .padding(.top, 28)
                            .opacity(logoVisible ? 1.0 : 0.0)

                        // 3-point value strip
                        HStack(alignment: .top, spacing: 16) {
                            valuePoint(
                                icon: "calendar.badge.checkmark",
                                title: "Quarterly Visits",
                                subtitle: "Professional inspections every 3 months"
                            )
                            valuePoint(
                                icon: "chart.bar.fill",
                                title: "Home Health Score",
                                subtitle: "10-system scored report card after every visit"
                            )
                            valuePoint(
                                icon: "phone.badge.checkmark",
                                title: "On-Call Crew",
                                subtitle: "Service requests handled without you managing it"
                            )
                        }
                        .padding(.horizontal, 24)
                        .padding(.top, 28)
                        .opacity(ctaVisible ? 1.0 : 0.0)

                        Spacer(minLength: 32)

                        // "Already a member?" above buttons
                        Button(action: onSignIn) {
                            Text("Already a member? Sign in")
                                .font(.custom("Georgia", size: 16))
                                .italic()
                                .foregroundStyle(.white.opacity(0.7))
                        }
                        .padding(.bottom, 16)
                        .opacity(ctaVisible ? 1.0 : 0.0)

                        // CTA area
                        VStack(spacing: 12) {
                            Button(action: onStart) {
                                Text("Book a Free Home Assessment")
                                    .font(.hmBody(18))
                                    .fontWeight(.semibold)
                                    .foregroundStyle(Color.hmNavy)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 18)
                                    .background(.white)
                                    .clipShape(RoundedRectangle(cornerRadius: 14))
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 14)
                                            .stroke(
                                                LinearGradient(
                                                    colors: [.clear, .clear, Color(red: 0.55, green: 0.35, blue: 0.55).opacity(0.3)],
                                                    startPoint: .top,
                                                    endPoint: .bottom
                                                ),
                                                lineWidth: 1.5
                                            )
                                    )
                                    .shadow(color: .black.opacity(0.15), radius: 12, y: 6)
                            }
                            .accessibilityHint("Start a free home health assessment quiz")

                            Button(action: onHowItWorks) {
                                Text("See How It Works")
                                    .font(.hmBody(16))
                                    .fontWeight(.medium)
                                    .foregroundStyle(.white)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 16)
                                    .background(Color.clear)
                                    .clipShape(RoundedRectangle(cornerRadius: 14))
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 14)
                                            .stroke(.white.opacity(0.5), lineWidth: 1.5)
                                    )
                            }
                        }
                        .padding(.horizontal, 36)
                        .padding(.bottom, geo.safeAreaInsets.bottom + 36)
                        .opacity(ctaVisible ? 1.0 : 0.0)
                        .offset(y: ctaVisible ? 0 : 20)
                    }
                    .frame(minHeight: geo.size.height)
                }
            }
        }
        .ignoresSafeArea()
        .onAppear {
            withAnimation(.easeOut(duration: 0.8).delay(0.2)) {
                logoVisible = true
            }
            withAnimation(.easeOut(duration: 0.6).delay(0.6)) {
                ctaVisible = true
            }
        }
    }

    private func valuePoint(icon: String, title: String, subtitle: String) -> some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.system(size: 22))
                .foregroundStyle(.white)

            Text(title)
                .font(.hmBody(13))
                .fontWeight(.semibold)
                .foregroundStyle(.white)
                .multilineTextAlignment(.center)

            Text(subtitle)
                .font(.hmCaption(11))
                .foregroundStyle(.white.opacity(0.7))
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
    }
}

// MARK: - Name Capture (before quiz)

struct NameCaptureView: View {
    @Binding var name: String
    @Binding var email: String
    let onContinue: () -> Void

    var isValid: Bool {
        !name.trimmingCharacters(in: .whitespaces).isEmpty &&
        email.contains("@") && email.contains(".")
    }

    var body: some View {
        VStack(spacing: 0) {
            // Header with logo
            VStack(spacing: 16) {
                HMLogo(style: .dark)
                    .scaleEffect(0.7)

                Text("Let\u{2019}s find out how your home is doing.")
                    .font(.hmHeading(24))
                    .foregroundStyle(Color.hmNavy)

                Text("Quick 10-question check. No commitment required.")
                    .font(.hmBody(15))
                    .foregroundStyle(Color.hmSecondaryText)
            }
            .padding(.top, 40)

            Spacer()

            VStack(spacing: 20) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("First name")
                        .font(.hmCaption(14))
                        .foregroundStyle(Color.hmSecondaryText)

                    TextField("", text: $name)
                        .font(.hmBody(17))
                        .padding(16)
                        .background(Color.hmCardBackground)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                        .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.hmDivider))
                        .textContentType(.givenName)
                        .autocorrectionDisabled()
                }

                VStack(alignment: .leading, spacing: 8) {
                    Text("Email address")
                        .font(.hmCaption(14))
                        .foregroundStyle(Color.hmSecondaryText)

                    TextField("", text: $email)
                        .font(.hmBody(17))
                        .padding(16)
                        .background(Color.hmCardBackground)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                        .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.hmDivider))
                        .textContentType(.emailAddress)
                        .keyboardType(.emailAddress)
                        .autocapitalization(.none)
                        .autocorrectionDisabled()
                }
            }
            .padding(.horizontal, 32)

            Spacer()

            HMPrimaryButton(title: "Start the Assessment") { onContinue() }
                .padding(.horizontal, 32)
                .padding(.bottom, 40)
                .opacity(isValid ? 1 : 0.5)
                .disabled(!isValid)
        }
    }
}

// MARK: - Member Login (sheet)

struct MemberLoginView: View {
    @EnvironmentObject var auth: AuthService
    @Environment(\.dismiss) var dismiss
    @State private var email = ""
    @State private var linkSent = false
    @State private var errorMessage: String?
    @State private var showTechLogin = false

    var body: some View {
        NavigationStack {
            VStack(spacing: 32) {
                HMLogo(style: .dark)
                    .padding(.top, 40)

                if linkSent {
                    VStack(spacing: 16) {
                        Image(systemName: "envelope.fill")
                            .font(.system(size: 48))
                            .foregroundStyle(Color.hmScoreGreen)

                        Text("Check your email")
                            .font(.hmHeading(22))

                        Text("We sent a sign-in link to\n\(email)")
                            .font(.hmBody(15))
                            .foregroundStyle(Color.hmSecondaryText)
                            .multilineTextAlignment(.center)
                    }
                } else {
                    VStack(spacing: 16) {
                        Text("Welcome back")
                            .font(.hmHeading(24))
                            .foregroundStyle(Color.hmNavy)

                        Text("Enter the email associated with\nyour membership")
                            .font(.hmBody(15))
                            .foregroundStyle(Color.hmSecondaryText)
                            .multilineTextAlignment(.center)
                    }

                    VStack(spacing: 20) {
                        TextField("Email address", text: $email)
                            .font(.hmBody(17))
                            .padding(16)
                            .background(Color.hmCardBackground)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                            .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.hmDivider))
                            .textContentType(.emailAddress)
                            .keyboardType(.emailAddress)
                            .autocapitalization(.none)
                            .autocorrectionDisabled()

                        if let error = errorMessage {
                            Text(error)
                                .font(.hmCaption(13))
                                .foregroundStyle(Color.hmScoreRed)
                        }

                        HMPrimaryButton(title: "Send Sign-In Link") {
                            Task {
                                do {
                                    try await auth.requestMagicLink(email: email)
                                    linkSent = true
                                } catch {
                                    errorMessage = "Could not send link. Please try again."
                                }
                            }
                        }
                        .disabled(email.isEmpty)
                    }
                    .padding(.horizontal, 32)

                    Button("Technician? Sign in here") {
                        showTechLogin = true
                    }
                    .font(.hmBody(14))
                    .foregroundStyle(Color.hmSecondaryText)
                }

                // Demo buttons
                Divider().padding(.horizontal, 32)
                VStack(spacing: 12) {
                    Text("Demo Mode")
                        .font(.hmCaption(12))
                        .foregroundStyle(Color.hmSecondaryText)

                    HStack(spacing: 12) {
                        Button("Demo Member") {
                            auth.loadDemoMember()
                            dismiss()
                        }
                        .font(.hmBody(14))
                        .padding(.horizontal, 16)
                        .padding(.vertical, 10)
                        .background(Color.hmNavy.opacity(0.1))
                        .clipShape(Capsule())

                        Button("Demo Tech") {
                            auth.loadDemoTech()
                            dismiss()
                        }
                        .font(.hmBody(14))
                        .padding(.horizontal, 16)
                        .padding(.vertical, 10)
                        .background(Color.hmNavy.opacity(0.1))
                        .clipShape(Capsule())
                    }
                }

                Spacer()
            }
            .background(Color.hmBackground)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                        .foregroundStyle(Color.hmNavy)
                }
            }
            .sheet(isPresented: $showTechLogin) {
                TechLoginView()
                    .environmentObject(auth)
            }
        }
    }
}

// MARK: - Tech Login (email/password)

struct TechLoginView: View {
    @EnvironmentObject var auth: AuthService
    @Environment(\.dismiss) var dismiss
    @State private var email = ""
    @State private var password = ""
    @State private var errorMessage: String?

    var body: some View {
        NavigationStack {
            VStack(spacing: 24) {
                Image(systemName: "wrench.and.screwdriver.fill")
                    .font(.system(size: 40))
                    .foregroundStyle(Color.hmNavy)
                    .padding(.top, 40)

                Text("Technician Login")
                    .font(.hmHeading(22))
                    .foregroundStyle(Color.hmNavy)

                VStack(spacing: 16) {
                    TextField("Email", text: $email)
                        .font(.hmBody(17))
                        .padding(16)
                        .background(Color.hmCardBackground)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                        .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.hmDivider))
                        .textContentType(.emailAddress)
                        .keyboardType(.emailAddress)
                        .autocapitalization(.none)

                    SecureField("Password", text: $password)
                        .font(.hmBody(17))
                        .padding(16)
                        .background(Color.hmCardBackground)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                        .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.hmDivider))
                        .textContentType(.password)

                    if let error = errorMessage {
                        Text(error)
                            .font(.hmCaption(13))
                            .foregroundStyle(Color.hmScoreRed)
                    }

                    HMPrimaryButton(title: "Sign In") {
                        Task {
                            do {
                                try await auth.loginWithPassword(email: email, password: password)
                                dismiss()
                            } catch {
                                errorMessage = "Invalid credentials. Please try again."
                            }
                        }
                    }
                    .disabled(email.isEmpty || password.isEmpty)
                }
                .padding(.horizontal, 32)

                Spacer()
            }
            .background(Color.hmBackground)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Cancel") { dismiss() }
                        .foregroundStyle(Color.hmNavy)
                }
            }
        }
    }
}
