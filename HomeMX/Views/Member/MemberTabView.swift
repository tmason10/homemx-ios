import SwiftUI

struct MemberTabView: View {
    @State private var selectedTab = 0
    @State private var showServiceRequest = false

    var body: some View {
        ZStack(alignment: .bottomTrailing) {
            TabView(selection: $selectedTab) {
                MemberHomeView()
                    .tabItem {
                        Image(systemName: "house.fill")
                        Text("Home")
                    }
                    .tag(0)

                MemberHistoryView()
                    .tabItem {
                        Image(systemName: "clock.fill")
                        Text("History")
                    }
                    .tag(1)

                MemberProfileView()
                    .tabItem {
                        Image(systemName: "person.fill")
                        Text("Me")
                    }
                    .tag(2)
            }
            .tint(Color.hmNavy)

            // Floating "Something needs attention?" button
            Button {
                showServiceRequest = true
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: "exclamationmark.bubble.fill")
                        .font(.system(size: 16))
                    Text("Need help?")
                        .font(.hmBody(14))
                        .fontWeight(.medium)
                }
                .foregroundStyle(.white)
                .padding(.horizontal, 18)
                .padding(.vertical, 14)
                .background(Color.hmNavy)
                .clipShape(Capsule())
                .shadow(color: .black.opacity(0.15), radius: 8, y: 4)
            }
            .padding(.trailing, 20)
            .padding(.bottom, 70)
            .accessibilityLabel("Submit a service request")
            .sheet(isPresented: $showServiceRequest) {
                ServiceRequestFlowView()
            }
        }
    }
}
