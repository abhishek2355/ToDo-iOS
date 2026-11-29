import FirebaseCore
import SwiftUI

@main struct MyApp: App {
    @StateObject var viewModel: ItemViewModel = ItemViewModel()
    @StateObject private var snackbarManager = SnackbarManager()

    init() {
        FirebaseApp.configure()
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(viewModel)
                .environmentObject(snackbarManager)
                .snackbarHost(using: snackbarManager)
        }
    }
}
