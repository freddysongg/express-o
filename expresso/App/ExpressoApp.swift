import SwiftUI

/**
 Main application entry point for express-o.

 This app uses SwiftUI App lifecycle and supports iOS 18.0+.
 The app initializes the Supabase client on launch and provides
 the root ContentView within a WindowGroup.

 - Author: express-o Team
 - Version: 1.0
 - iOS: 18.0+
 */
@main
struct ExpressoApp: App {

    /**
     Initialize app dependencies on launch.
     Currently sets up the Supabase client connection.
     */
    init() {
        setupDependencies()
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .preferredColorScheme(.dark)
                .tint(.roastOrange)
        }
    }

    /**
     Configure application dependencies and services.

     This method initializes:
     - Supabase client connection
     - Analytics (future)
     - Push notifications (future)
     */
    private func setupDependencies() {
        _ = DatabaseClient.shared

        #if DEBUG
        print("🚀 express-o launched successfully")
        print("📊 Supabase client initialized: \(DatabaseClient.shared.isConfigured ? "✅" : "❌")")
        #endif
    }
}
