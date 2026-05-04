import SwiftUI

struct MemberProfileView: View {
    @EnvironmentObject var auth: AuthService
    @State private var showContactAlert = false
    @State private var showShareSheet = false

    // Demo data: Sarah Mitchell
    private let memberSince = "February 2025"
    private let tier = "Membership"
    private let tierPrice = "$136-166/mo"
    private let address = "4823 River Oaks Blvd, Houston TX 77019"

    // Referral data
    private let referralCount = 2
    private let referralBenefit = "10% off"
    private let referralCode = "SARAH-HMX"
    private let referrals: [(name: String, status: String)] = [
        ("Jennifer Adams", "Member"),
        ("Mark Thompson", "Assessed"),
    ]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    // Member Info
                    HMCard {
                        VStack(spacing: 16) {
                            // Avatar
                            Circle()
                                .fill(Color.hmNavy.opacity(0.1))
                                .frame(width: 72, height: 72)
                                .overlay(
                                    Text(initials)
                                        .font(.hmHeading(24))
                                        .foregroundStyle(Color.hmNavy)
                                )

                            VStack(spacing: 4) {
                                Text(auth.currentUser?.firstName ?? "Sarah")
                                    .font(.hmHeading(22))
                                    .foregroundStyle(Color.hmNavy)
                                + Text(" ")
                                + Text(auth.currentUser?.lastName ?? "Mitchell")
                                    .font(.hmHeading(22))
                                    .foregroundStyle(Color.hmNavy)

                                Text(auth.currentUser?.email ?? "sarah.mitchell@email.com")
                                    .font(.hmBody(14))
                                    .foregroundStyle(Color.hmSecondaryText)

                                Text(address)
                                    .font(.hmBody(13))
                                    .foregroundStyle(Color.hmSecondaryText)
                                    .multilineTextAlignment(.center)
                            }

                            HStack(spacing: 6) {
                                Image(systemName: "star.fill")
                                    .font(.system(size: 10))
                                Text("Member since \(memberSince)")
                                    .font(.hmCaption(13))
                            }
                            .foregroundStyle(Color.hmNavy.opacity(0.7))
                        }
                    }

                    // Membership Details
                    HMCard {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Membership")
                                .font(.hmSubheading(17))
                                .foregroundStyle(Color.hmNavy)

                            HStack {
                                Text("Current tier")
                                    .font(.hmBody(14))
                                    .foregroundStyle(Color.hmSecondaryText)
                                Spacer()
                                Text(tier)
                                    .font(.hmBody(14))
                                    .fontWeight(.medium)
                                    .foregroundStyle(Color.hmNavy)
                            }

                            Divider()

                            HStack {
                                Text("Billing")
                                    .font(.hmBody(14))
                                    .foregroundStyle(Color.hmSecondaryText)
                                Spacer()
                                Text("Managed by HOME Mx")
                                    .font(.hmBody(14))
                                    .foregroundStyle(Color.hmSecondaryText)
                                    .italic()
                            }

                            Divider()

                            VStack(alignment: .leading, spacing: 4) {
                                Text("Plan includes:")
                                    .font(.hmCaption(13))
                                    .foregroundStyle(Color.hmSecondaryText)

                                VStack(alignment: .leading, spacing: 6) {
                                    benefitRow("Quarterly professional inspections")
                                    benefitRow("10-system home health scoring")
                                    benefitRow("Photo-documented report cards")
                                    benefitRow("Priority service requests")
                                    benefitRow("Document storage vault")
                                }
                            }
                        }
                    }

                    // Referral Program
                    HMCard {
                        VStack(alignment: .leading, spacing: 16) {
                            Text("Invite a Neighbour to the Program")
                                .font(.hmSubheading(17))
                                .foregroundStyle(Color.hmNavy)

                            // Current benefit
                            HStack {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text("\(referralCount) referred")
                                        .font(.hmBody(16))
                                        .fontWeight(.medium)
                                        .foregroundStyle(Color.hmNavy)
                                    Text("Current benefit: \(referralBenefit)")
                                        .font(.hmCaption(13))
                                        .foregroundStyle(Color.hmScoreGreen)
                                }
                                Spacer()
                            }

                            // Tier display
                            VStack(spacing: 8) {
                                referralTier(count: 1, benefit: "10% off", reached: referralCount >= 1)
                                referralTier(count: 5, benefit: "50% off", reached: referralCount >= 5)
                                referralTier(count: 10, benefit: "Free year", reached: referralCount >= 10)
                            }

                            // Share button
                            Button {
                                showShareSheet = true
                            } label: {
                                HStack {
                                    Image(systemName: "square.and.arrow.up")
                                    Text("Share Your Referral Link")
                                }
                                .font(.hmBody(15))
                                .fontWeight(.medium)
                                .foregroundStyle(.white)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 14)
                                .background(Color.hmNavy)
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                            }

                            // Referral history
                            if !referrals.isEmpty {
                                Divider()
                                ForEach(Array(referrals.enumerated()), id: \.offset) { _, ref in
                                    HStack {
                                        Text(ref.name)
                                            .font(.hmBody(14))
                                            .foregroundStyle(Color.hmNavy)
                                        Spacer()
                                        Text(ref.status)
                                            .font(.hmCaption(12))
                                            .foregroundStyle(ref.status == "Member" ? Color.hmScoreGreen : Color.hmSecondaryText)
                                            .padding(.horizontal, 10)
                                            .padding(.vertical, 3)
                                            .background((ref.status == "Member" ? Color.hmScoreGreen : Color.hmSecondaryText).opacity(0.1))
                                            .clipShape(Capsule())
                                    }
                                }
                            }
                        }
                    }

                    // Support
                    HMCard {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Support")
                                .font(.hmSubheading(17))
                                .foregroundStyle(Color.hmNavy)

                            Button {
                                showContactAlert = true
                            } label: {
                                supportRow(icon: "phone.fill", text: "Call Support")
                            }

                            Button {
                                showContactAlert = true
                            } label: {
                                supportRow(icon: "message.fill", text: "Text Support")
                            }

                            Button {
                                showContactAlert = true
                            } label: {
                                supportRow(icon: "envelope.fill", text: "Email Support")
                            }
                        }
                    }
                    .alert("Contact", isPresented: $showContactAlert) {
                        Button("OK", role: .cancel) { }
                    } message: {
                        Text("This will connect to the owner's contact info once the app is live.")
                    }

                    // Sign out
                    Button {
                        auth.signOut()
                    } label: {
                        Text("Sign Out")
                            .font(.hmBody(14))
                            .foregroundStyle(Color.hmSecondaryText)
                    }
                    .padding(.top, 8)

                    // App version
                    VStack(spacing: 6) {
                        HMLogo(style: .icon)
                            .opacity(0.3)
                        Text("Version 2.0.0")
                            .font(.hmCaption(11))
                            .foregroundStyle(Color.hmSecondaryText.opacity(0.5))
                    }
                    .padding(.top, 16)
                    .padding(.bottom, 100)
                }
                .padding(.horizontal, 20)
                .padding(.top, 8)
            }
            .background(Color.hmBackground)
            .navigationTitle("Me")
            .navigationBarTitleDisplayMode(.large)
            .sheet(isPresented: $showShareSheet) {
                ShareSheet(items: ["Check out HOME Mx \u{2014} professional home maintenance for people who don\u{2019}t want homework. homemx.com"])
            }
        }
    }

    private var initials: String {
        let first = auth.currentUser?.firstName?.prefix(1) ?? "S"
        let last = auth.currentUser?.lastName?.prefix(1) ?? "M"
        return "\(first)\(last)"
    }

    private func benefitRow(_ text: String) -> some View {
        HStack(spacing: 8) {
            Image(systemName: "checkmark")
                .font(.system(size: 12, weight: .bold))
                .foregroundStyle(Color.hmScoreGreen)
            Text(text)
                .font(.hmBody(14))
                .foregroundStyle(Color.hmNavy)
        }
    }

    private func referralTier(count: Int, benefit: String, reached: Bool) -> some View {
        HStack {
            Image(systemName: reached ? "checkmark.circle.fill" : "circle")
                .foregroundStyle(reached ? Color.hmScoreGreen : Color.hmSecondaryText)
                .font(.system(size: 16))

            Text("\(count) referral\(count == 1 ? "" : "s")")
                .font(.hmBody(14))
                .foregroundStyle(Color.hmNavy)

            Spacer()

            Text(benefit)
                .font(.hmBody(14))
                .fontWeight(.medium)
                .foregroundStyle(reached ? Color.hmScoreGreen : Color.hmSecondaryText)
        }
    }

    private func supportRow(icon: String, text: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 16))
                .foregroundStyle(Color.hmNavy)
                .frame(width: 36, height: 36)
                .background(Color.hmNavy.opacity(0.06))
                .clipShape(RoundedRectangle(cornerRadius: 8))

            Text(text)
                .font(.hmBody(15))
                .foregroundStyle(Color.hmNavy)

            Spacer()

            Image(systemName: "chevron.right")
                .font(.system(size: 12))
                .foregroundStyle(Color.hmSecondaryText)
        }
    }
}

// MARK: - Share Sheet

struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }

    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}
