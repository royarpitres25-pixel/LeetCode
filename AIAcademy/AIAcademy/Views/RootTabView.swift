import SwiftUI

struct RootTabView: View {
    var body: some View {
        TabView {
            HomeView()
                .tabItem { Label("Learn", systemImage: "brain.head.profile") }
            GlossaryView()
                .tabItem { Label("Glossary", systemImage: "book") }
        }
    }
}

#Preview {
    RootTabView()
        .environmentObject(ProgressStore())
}
