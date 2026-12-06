import SwiftUI

@main
struct AIAcademyApp: App {
    @StateObject private var progressStore = ProgressStore()

    var body: some Scene {
        WindowGroup {
            RootTabView()
                .environmentObject(progressStore)
        }
    }
}
