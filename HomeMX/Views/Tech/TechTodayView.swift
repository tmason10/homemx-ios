import SwiftUI

struct TechTodayView: View {
    @State private var showMap = false
    @State private var showEndVisitConfirm = false
    @State private var showPropertyDetail: DemoRoute? = nil
    @State private var showNotificationBanner = false
    @State private var navigateToChecklist = false

    // Demo data: Robert Chen's route
    @State private var routes: [DemoRoute] = [
        DemoRoute(name: "Sarah Mitchell", address: "4823 River Oaks Blvd", time: "9:00 AM", status: .active),
        DemoRoute(name: "David Park", address: "1205 Memorial Dr", time: "11:30 AM", status: .pending),
    ]

    // Active visit state
    @State private var clockedIn = true
    @State private var elapsedSeconds = 47 * 60 // Start at 47 min in seconds
    private let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    // Tech greeting
                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Good morning, Robert.")
                                .font(.hmSubheading(17))
                                .foregroundStyle(Color.hmNavy)
                            Text("2 properties today")
                                .font(.hmCaption(13))
                                .foregroundStyle(Color.hmSecondaryText)
                        }
                        Spacer()
                        HMLogo(style: .icon)
                            .opacity(0.4)
                    }
                    .padding(.horizontal, 4)

                    // Active visit card (when geofence triggers)
                    if let active = routes.first(where: { $0.status == .active }) {
                        activeVisitCard(active)
                    }

                    // Route list
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Text("Today's Route")
                                .font(.hmSubheading(17))
                                .foregroundStyle(Color.hmNavy)

                            Spacer()

                            Button {
                                // Open Apple Maps with both stops
                                let urlString = "maps://?daddr=4823+River+Oaks+Blvd+Houston+TX&daddr=1205+Memorial+Dr+Houston+TX"
                                if let url = URL(string: urlString) {
                                    UIApplication.shared.open(url)
                                }
                            } label: {
                                HStack(spacing: 4) {
                                    Image(systemName: "map")
                                        .font(.system(size: 14))
                                    Text("Map")
                                        .font(.hmCaption(13))
                                }
                                .foregroundStyle(Color.hmNavy)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 6)
                                .background(Color.hmNavy.opacity(0.08))
                                .clipShape(Capsule())
                            }
                        }

                        ForEach(routes) { route in
                            routeCard(route)
                        }
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 8)
                .padding(.bottom, 100)
            }
            .background(Color.hmTechBackground)
            .navigationTitle("Today")
            .navigationBarTitleDisplayMode(.large)
            .onReceive(timer) { _ in
                if routes.contains(where: { $0.status == .active }) {
                    elapsedSeconds += 1
                }
            }
            .alert("End Visit", isPresented: $showEndVisitConfirm) {
                Button("Confirm") {
                    if let idx = routes.firstIndex(where: { $0.status == .active }) {
                        routes[idx] = DemoRoute(name: routes[idx].name, address: routes[idx].address, time: routes[idx].time, status: .complete)
                    }
                }
                Button("Cancel", role: .cancel) { }
            } message: {
                Text("Mark this visit as complete? This will clock you out.")
            }
            .sheet(item: $showPropertyDetail) { route in
                PropertyDetailSheet(route: route)
            }
            .overlay(alignment: .top) {
                if showNotificationBanner {
                    HStack {
                        Image(systemName: "bell.fill")
                            .foregroundStyle(.white)
                        Text("You\u{2019}ve arrived. Tap to start your visit.")
                            .font(.hmBody(14))
                            .foregroundStyle(.white)
                    }
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(Color.hmNavy)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                    .padding(.horizontal, 16)
                    .transition(.move(edge: .top).combined(with: .opacity))
                }
            }
            .navigationDestination(isPresented: $navigateToChecklist) {
                TechChecklistView()
            }
        }
    }

    private var elapsedTimeString: String {
        let mins = elapsedSeconds / 60
        let secs = elapsedSeconds % 60
        if mins >= 60 {
            return String(format: "%dh %02dm", mins / 60, mins % 60)
        }
        return String(format: "%d:%02d", mins, secs)
    }

    private func activeVisitCard(_ route: DemoRoute) -> some View {
        HMCard {
            VStack(alignment: .leading, spacing: 14) {
                HStack {
                    Circle()
                        .fill(Color.hmScoreGreen)
                        .frame(width: 10, height: 10)
                    Text("Active Visit")
                        .font(.hmCaption(13))
                        .foregroundStyle(Color.hmScoreGreen)
                        .fontWeight(.semibold)
                    Spacer()
                    Text(elapsedTimeString)
                        .font(.hmScore(20))
                        .foregroundStyle(Color.hmNavy)
                }

                VStack(alignment: .leading, spacing: 4) {
                    Text(route.name)
                        .font(.hmBody(17))
                        .fontWeight(.semibold)
                        .foregroundStyle(Color.hmNavy)
                    Text(route.address)
                        .font(.hmBody(14))
                        .foregroundStyle(Color.hmSecondaryText)
                    Text("Arrived \(route.time)")
                        .font(.hmCaption(13))
                        .foregroundStyle(Color.hmSecondaryText)
                }

                HStack(spacing: 12) {
                    Button {
                        navigateToChecklist = true
                    } label: {
                        HStack {
                            Image(systemName: "checklist")
                            Text("Start Checklist")
                        }
                        .font(.hmBody(15))
                        .fontWeight(.medium)
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 13)
                        .background(Color.hmNavy)
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                    }

                    Button {
                        showEndVisitConfirm = true
                    } label: {
                        Text("End Visit")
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
        }
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(Color.hmScoreGreen.opacity(0.3), lineWidth: 2)
        )
    }

    private func routeCard(_ route: DemoRoute) -> some View {
        HMCard {
            VStack(spacing: 12) {
                Button {
                    showPropertyDetail = route
                } label: {
                    HStack(spacing: 14) {
                        Circle()
                            .fill(route.statusColor)
                            .frame(width: 10, height: 10)

                        VStack(alignment: .leading, spacing: 4) {
                            Text(route.name)
                                .font(.hmBody(15))
                                .fontWeight(.medium)
                                .foregroundStyle(Color.hmNavy)

                            Text(route.address)
                                .font(.hmBody(13))
                                .foregroundStyle(Color.hmSecondaryText)
                        }

                        Spacer()

                        VStack(alignment: .trailing, spacing: 4) {
                            Text(route.time)
                                .font(.hmBody(14))
                                .fontWeight(.medium)
                                .foregroundStyle(Color.hmNavy)

                            Text(route.status.displayName)
                                .font(.hmCaption(11))
                                .foregroundStyle(route.statusColor)
                        }
                    }
                }
                .buttonStyle(.plain)

                if route.status == .pending {
                    Button {
                        simulateArrival(route)
                    } label: {
                        Text("Simulate Arrival")
                            .font(.hmCaption(13))
                            .fontWeight(.medium)
                            .foregroundStyle(Color.hmNavy)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 8)
                            .background(Color.hmNavy.opacity(0.08))
                            .clipShape(RoundedRectangle(cornerRadius: 8))
                    }
                }
            }
        }
    }

    private func simulateArrival(_ route: DemoRoute) {
        if let idx = routes.firstIndex(where: { $0.id == route.id }) {
            routes[idx] = DemoRoute(name: route.name, address: route.address, time: route.time, status: .active)
            elapsedSeconds = 0
            showNotificationBanner = true
            withAnimation(.easeOut(duration: 0.3).delay(3)) {
                showNotificationBanner = false
            }
        }
    }
}

// MARK: - Demo Route

struct DemoRoute: Identifiable {
    let id = UUID()
    let name: String
    let address: String
    let time: String
    let status: RouteStatus
}

extension RouteStatus {
    var displayName: String {
        switch self {
        case .pending: return "Pending"
        case .enRoute: return "En Route"
        case .active: return "Active"
        case .complete: return "Complete"
        }
    }
}

extension DemoRoute {
    var statusColor: Color {
        switch status {
        case .pending: return .hmSecondaryText
        case .enRoute: return .hmScoreAmber
        case .active: return .hmScoreGreen
        case .complete: return .hmNavy
        }
    }
}

// MARK: - Property Detail Sheet

struct PropertyDetailSheet: View {
    let route: DemoRoute
    @Environment(\.dismiss) var dismiss

    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                HMCard {
                    VStack(alignment: .leading, spacing: 12) {
                        Text(route.name)
                            .font(.hmHeading(20))
                            .foregroundStyle(Color.hmNavy)

                        HStack(spacing: 8) {
                            Image(systemName: "mappin.circle.fill")
                                .foregroundStyle(Color.hmNavy)
                            Text(route.address + ", Houston TX")
                                .font(.hmBody(15))
                                .foregroundStyle(Color.hmSecondaryText)
                        }

                        HStack(spacing: 8) {
                            Image(systemName: "clock")
                                .foregroundStyle(Color.hmNavy)
                            Text("Scheduled: \(route.time)")
                                .font(.hmBody(15))
                                .foregroundStyle(Color.hmSecondaryText)
                        }

                        HStack(spacing: 8) {
                            Image(systemName: "circle.fill")
                                .font(.system(size: 8))
                                .foregroundStyle(route.statusColor)
                            Text("Status: \(route.status.displayName)")
                                .font(.hmBody(15))
                                .foregroundStyle(Color.hmSecondaryText)
                        }

                        Text("Visit type: Quarterly")
                            .font(.hmBody(14))
                            .foregroundStyle(Color.hmSecondaryText)
                    }
                }
                .padding(.horizontal, 20)

                Button {
                    let address = route.address.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
                    if let url = URL(string: "maps://?daddr=\(address)+Houston+TX") {
                        UIApplication.shared.open(url)
                    }
                } label: {
                    HStack {
                        Image(systemName: "arrow.triangle.turn.up.right.diamond.fill")
                        Text("Get Directions")
                    }
                    .font(.hmBody(16))
                    .fontWeight(.medium)
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(Color.hmNavy)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                }
                .padding(.horizontal, 20)

                Spacer()
            }
            .padding(.top, 20)
            .background(Color.hmTechBackground)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                        .foregroundStyle(Color.hmNavy)
                }
            }
        }
    }
}
