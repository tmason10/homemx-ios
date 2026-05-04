import SwiftUI

struct TechTabView: View {
    @State private var selectedTab = 0

    var body: some View {
        TabView(selection: $selectedTab) {
            TechTodayView()
                .tabItem {
                    Image(systemName: "map.fill")
                    Text("Today")
                }
                .tag(0)

            TechChecklistView()
                .tabItem {
                    Image(systemName: "checklist")
                    Text("Checklist")
                }
                .tag(1)

            TechQueueView()
                .tabItem {
                    Image(systemName: "tray.full.fill")
                    Text("Queue")
                }
                .tag(2)

            TechTimeView()
                .tabItem {
                    Image(systemName: "clock.fill")
                    Text("Time")
                }
                .tag(3)
        }
        .tint(Color.hmNavy)
    }
}
