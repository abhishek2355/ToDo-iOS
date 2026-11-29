import SwiftUI
import FirebaseCore

@main struct MyApp: App {
    @StateObject var viewModel: ItemViewModel = ItemViewModel()
    @StateObject private var snackbarManager = SnackbarManager()
    
    init() {
        FirebaseApp.configure()
        print("FirebaseApp.configured!")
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

//ToDo/
//├── App/
//│   └── MyApp.swift
//├── DesignSystem/
//│   ├── Tokens/
//│   │   ├── Colors.swift
//│   │   ├── Spacing.swift
//│   │   ├── Sizes.swift
//│   │   ├── Typography.swift
//│   │   ├── CornerRadius.swift
//│   │   └── Borders.swift
//│   ├── Theme/
//│   │   └── AppTheme.swift
//│   └── Components/
//│       ├── PrimaryButton.swift
//│       ├── TaskRow.swift
//│       ├── EmptyStateView.swift
//│       └── TextFieldStyle.swift
//├── Features/
//│   └── Tasks/
//│       ├── Views/
//│       │   ├── ListView.swift
//│       │   └── AddItemView.swift
//│       ├── ViewModels/
//│       │   └── ItemViewModel.swift
//│       └── Models/
//│           └── ItemModel.swift
//├── Services/
//│   └── TaskService.swift
//└── Assets.xcassets/
//    └── Colors/
//        ├── Primary.colorset/
//        ├── Background.colorset/
//        └── TextPrimary.colorset/
