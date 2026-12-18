import SwiftUI

@main
struct BuckMeApp: App {
    @StateObject private var store = BuckMeStore()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(store)
                .preferredColorScheme(.dark)
        }
    }
}
