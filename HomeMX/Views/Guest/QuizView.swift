import SwiftUI

struct QuizQuestion {
    let number: Int
    let text: String
    let options: [String]
}

private let questions: [QuizQuestion] = [
    QuizQuestion(number: 1, text: "What is your ZIP code?", options: []),
    QuizQuestion(number: 2, text: "How old is your home?", options: ["Under 5 years", "5-15 years", "15-30 years", "30+ years"]),
    QuizQuestion(number: 3, text: "When was your HVAC last professionally serviced?", options: ["Within 1 year", "1-3 years", "3+ years", "Don't know"]),
    QuizQuestion(number: 4, text: "When was your roof last inspected?", options: ["Within 1 year", "1-3 years", "3+ years", "Don't know"]),
    QuizQuestion(number: 5, text: "Do you have any known plumbing concerns?", options: ["Yes", "No", "Not sure"]),
    QuizQuestion(number: 6, text: "Does your home have a pool?", options: ["Yes", "No"]),
    QuizQuestion(number: 7, text: "Does your home have a septic system?", options: ["Yes", "No"]),
    QuizQuestion(number: 8, text: "Approximately what is your home's square footage?", options: ["Under 2,000", "2,000-4,000", "4,000-6,000", "6,000+"]),
    QuizQuestion(number: 9, text: "How long have you owned this home?", options: ["Under 2 years", "2-5 years", "5-10 years", "10+ years"]),
    QuizQuestion(number: 10, text: "How confident are you that all major home systems are properly maintained?", options: ["Very confident", "Somewhat confident", "Not very confident", "I honestly don't know"]),
]

struct QuizView: View {
    @Binding var answers: [Int: String]
    let onComplete: () -> Void
    let onBack: () -> Void

    @State private var currentIndex = 0
    @State private var zipCode = ""

    private var question: QuizQuestion { questions[currentIndex] }
    private var progress: CGFloat { CGFloat(currentIndex + 1) / CGFloat(questions.count) }

    var body: some View {
        VStack(spacing: 0) {
            // Progress bar + back
            HStack {
                Button(action: goBack) {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 18, weight: .medium))
                        .foregroundStyle(Color.hmNavy)
                }
                .accessibilityLabel("Go back")

                Spacer()

                Text("\(currentIndex + 1) of \(questions.count)")
                    .font(.hmCaption(14))
                    .foregroundStyle(Color.hmSecondaryText)

                Spacer()

                // Invisible spacer for balance
                Image(systemName: "chevron.left")
                    .font(.system(size: 18))
                    .opacity(0)
            }
            .padding(.horizontal, 24)
            .padding(.top, 16)

            // Progress bar
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 3)
                        .fill(Color.hmDivider)
                        .frame(height: 4)

                    RoundedRectangle(cornerRadius: 3)
                        .fill(Color.hmNavy)
                        .frame(width: geo.size.width * progress, height: 4)
                        .animation(.easeInOut(duration: 0.3), value: progress)
                }
            }
            .frame(height: 4)
            .padding(.horizontal, 24)
            .padding(.top, 16)

            Spacer()

            // Question
            VStack(spacing: 32) {
                Text(question.text)
                    .font(.hmHeading(22))
                    .foregroundStyle(Color.hmNavy)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 32)
                    .id(currentIndex)
                    .transition(.asymmetric(
                        insertion: .move(edge: .trailing).combined(with: .opacity),
                        removal: .move(edge: .leading).combined(with: .opacity)
                    ))

                // Answer options
                if question.number == 1 {
                    // ZIP code: text input with auto-advance
                    VStack(spacing: 16) {
                        TextField("ZIP code", text: $zipCode)
                            .font(.hmScore(32))
                            .multilineTextAlignment(.center)
                            .keyboardType(.numberPad)
                            .frame(maxWidth: 200)
                            .padding(.vertical, 16)
                            .background(Color.hmCardBackground)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                            .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.hmDivider))
                            .onChange(of: zipCode) { _, newValue in
                                // Limit to 5 digits and auto-advance
                                let filtered = String(newValue.prefix(5).filter { $0.isNumber })
                                if filtered != newValue { zipCode = filtered }
                                if filtered.count == 5 {
                                    answers[1] = filtered
                                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                                        advance()
                                    }
                                }
                            }
                    }
                } else {
                    // Multiple choice: full-width buttons
                    VStack(spacing: 12) {
                        ForEach(question.options, id: \.self) { option in
                            Button {
                                answers[question.number] = option
                                if currentIndex == questions.count - 1 {
                                    onComplete()
                                } else {
                                    advance()
                                }
                            } label: {
                                HStack {
                                    Text(option)
                                        .font(.hmBody(17))
                                        .foregroundStyle(
                                            answers[question.number] == option ? .white : Color.hmNavy
                                        )
                                    Spacer()
                                }
                                .padding(.vertical, 18)
                                .padding(.horizontal, 20)
                                .background(
                                    answers[question.number] == option ? Color.hmNavy : Color.hmCardBackground
                                )
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(Color.hmNavy.opacity(0.2), lineWidth: 1)
                                )
                            }
                            .accessibilityAddTraits(.isButton)
                        }
                    }
                    .padding(.horizontal, 32)
                    .id(currentIndex)
                    .transition(.asymmetric(
                        insertion: .move(edge: .trailing).combined(with: .opacity),
                        removal: .move(edge: .leading).combined(with: .opacity)
                    ))
                }
            }

            Spacer()
            Spacer()
        }
        .animation(.easeInOut(duration: 0.3), value: currentIndex)
    }

    private func advance() {
        withAnimation {
            currentIndex = min(currentIndex + 1, questions.count - 1)
        }
    }

    private func goBack() {
        if currentIndex > 0 {
            withAnimation { currentIndex -= 1 }
        } else {
            onBack()
        }
    }
}

// MARK: - Score Results (Screen 3)

struct ScoreResultsView: View {
    let score: Int
    let riskAreas: [RiskArea]
    let guestName: String
    let onBook: () -> Void
    let onLearnMore: () -> Void

    var headline: String {
        switch score {
        case 85...100: return "Your home is in great shape, \(guestName)."
        case 70...84: return "Your home has a few areas to watch, \(guestName)."
        case 50...69: return "Your home has some areas that need attention."
        default: return "Your home needs professional attention, \(guestName)."
        }
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 28) {
                // Brand mark
                HMLogo(style: .dark)
                    .scaleEffect(0.6)
                    .opacity(0.4)
                    .padding(.top, 24)

                // Score gauge
                ScoreGauge(score: score, size: 200)

                Text(headline)
                    .font(.hmSubheading(17))
                    .foregroundStyle(Color.hmNavy)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 32)

                // Risk cards
                if !riskAreas.isEmpty {
                    VStack(spacing: 12) {
                        ForEach(Array(riskAreas.enumerated()), id: \.offset) { _, risk in
                            RiskCard(
                                systemName: risk.system,
                                riskLevel: risk.riskLevel,
                                explanation: risk.explanation
                            )
                        }
                    }
                    .padding(.horizontal, 24)
                }

                // CTA section
                VStack(spacing: 12) {
                    Text("Here's what HOME Mx would handle for you")
                        .font(.hmSubheading(16))
                        .foregroundStyle(Color.hmNavy)
                        .italic()
                        .multilineTextAlignment(.center)

                    Text(membershipSummary)
                        .font(.hmBody(14))
                        .foregroundStyle(Color.hmSecondaryText)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 8)
                }
                .padding(.horizontal, 24)

                Text("Serving Houston homeowners since 2009.")
                    .font(.custom("Georgia", size: 14))
                    .italic()
                    .foregroundStyle(Color.hmSecondaryText)
                    .padding(.top, 4)

                VStack(spacing: 12) {
                    HMPrimaryButton(title: "Request a Free Visit") { onBook() }
                    HMSecondaryButton(title: "See What Membership Includes") { onLearnMore() }
                }
                .padding(.horizontal, 32)
                .padding(.bottom, 40)
            }
        }
        .background(Color.hmBackground)
    }

    private var membershipSummary: String {
        let systems = riskAreas.map(\.system)
        if systems.isEmpty {
            return "Regular professional maintenance keeps your home in top condition and protects your investment."
        }
        let systemList = systems.joined(separator: ", ")
        return "Your \(systemList) would receive regular professional maintenance, monitoring, and expert attention."
    }
}

// MARK: - Booking View (Screen 4)

struct BookingView: View {
    let guestName: String
    let guestEmail: String
    let onSubmit: () -> Void
    let onBack: () -> Void

    @State private var phone = ""
    @State private var preferredContact = "Call"
    @State private var notes = ""
    @State private var submitted = false

    var body: some View {
        if submitted {
            // Confirmation
            VStack(spacing: 24) {
                Spacer()

                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 64))
                    .foregroundStyle(Color.hmScoreGreen)

                Text("You're all set, \(guestName)!")
                    .font(.hmHeading(24))
                    .foregroundStyle(Color.hmNavy)

                Text("Our team will call you within one business day to schedule your free home assessment.")
                    .font(.hmBody(16))
                    .foregroundStyle(Color.hmSecondaryText)
                    .multilineTextAlignment(.center)

                HMLogo(style: .dark)
                    .padding(.top, 24)

                Spacer()
            }
            .padding(.horizontal, 32)
            .background(Color.hmBackground)
        } else {
            VStack(spacing: 0) {
                HStack {
                    Button(action: onBack) {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 18, weight: .medium))
                            .foregroundStyle(Color.hmNavy)
                    }
                    Spacer()
                }
                .padding(.horizontal, 24)
                .padding(.top, 16)

                ScrollView {
                    VStack(spacing: 24) {
                        Text("Book Your Free\nHome Assessment")
                            .font(.hmHeading(24))
                            .foregroundStyle(Color.hmNavy)
                            .multilineTextAlignment(.center)
                            .padding(.top, 24)

                        VStack(spacing: 16) {
                            // Phone (optional)
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Phone number (optional)")
                                    .font(.hmCaption(14))
                                    .foregroundStyle(Color.hmSecondaryText)

                                TextField("", text: $phone)
                                    .font(.hmBody(17))
                                    .padding(16)
                                    .background(Color.hmCardBackground)
                                    .clipShape(RoundedRectangle(cornerRadius: 12))
                                    .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.hmDivider))
                                    .keyboardType(.phonePad)
                                    .textContentType(.telephoneNumber)
                            }

                            // Preferred contact
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Preferred contact method")
                                    .font(.hmCaption(14))
                                    .foregroundStyle(Color.hmSecondaryText)

                                HStack(spacing: 12) {
                                    ForEach(["Call", "Text", "Email"], id: \.self) { method in
                                        Button {
                                            preferredContact = method
                                        } label: {
                                            Text(method)
                                                .font(.hmBody(15))
                                                .foregroundStyle(
                                                    preferredContact == method ? .white : Color.hmNavy
                                                )
                                                .frame(maxWidth: .infinity)
                                                .padding(.vertical, 14)
                                                .background(
                                                    preferredContact == method ? Color.hmNavy : Color.hmCardBackground
                                                )
                                                .clipShape(RoundedRectangle(cornerRadius: 10))
                                                .overlay(
                                                    RoundedRectangle(cornerRadius: 10)
                                                        .stroke(Color.hmNavy.opacity(0.2), lineWidth: 1)
                                                )
                                        }
                                    }
                                }
                            }

                            // Notes
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Anything specific you'd like us to know?")
                                    .font(.hmCaption(14))
                                    .foregroundStyle(Color.hmSecondaryText)
                                    .italic()

                                TextEditor(text: $notes)
                                    .font(.hmBody(16))
                                    .frame(minHeight: 100)
                                    .padding(12)
                                    .background(Color.hmCardBackground)
                                    .clipShape(RoundedRectangle(cornerRadius: 12))
                                    .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.hmDivider))
                                    .scrollContentBackground(.hidden)
                            }
                        }
                        .padding(.horizontal, 32)

                        HMPrimaryButton(title: "Submit") {
                            onSubmit()
                            withAnimation { submitted = true }
                        }
                        .padding(.horizontal, 32)
                        .padding(.bottom, 40)
                    }
                }
            }
            .background(Color.hmBackground)
        }
    }
}
