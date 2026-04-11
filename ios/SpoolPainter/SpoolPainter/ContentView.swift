import SwiftUI

struct ContentView: View {
    @StateObject private var viewModel = MainViewModel()

    var body: some View {
        MainScreen(viewModel: viewModel)
            .sheet(isPresented: $viewModel.showSettings) {
                SettingsScreen(
                    spoolmanUrl: viewModel.spoolmanUrl,
                    spoolmanSortBy: viewModel.spoolmanSortBy,
                    onSave: { url, sort in viewModel.handleSettingsSave(url: url, sort: sort) },
                    onBack: { viewModel.showSettings = false }
                )
            }
            .onAppear { viewModel.loadSettings() }
    }
}
