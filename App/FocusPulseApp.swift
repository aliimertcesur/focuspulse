import SwiftUI

@main
struct FocusPulseApp: App {
    @State private var viewModel = FocusDashboardViewModel()

    var body: some Scene {
        WindowGroup {
            TabView {
                FocusTimerView(viewModel: viewModel)
                    .tabItem {
                        Label("Focus", systemImage: "timer")
                    }

                FocusAnalyticsView(viewModel: viewModel)
                    .tabItem {
                        Label("Analytics", systemImage: "chart.bar.xaxis")
                    }
            }
            .preferredColorScheme(.dark)
        }
    }
}
