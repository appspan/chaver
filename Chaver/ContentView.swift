import SwiftUI

struct ContentView: View {
    var body: some View {
        TabView {
            NavigationStack {
                RecordView()
            }
            .tabItem {
                Label("Record", systemImage: "mic.fill")
            }

            NavigationStack {
                AskView()
            }
            .tabItem {
                Label("Ask", systemImage: "bubble.left.and.bubble.right.fill")
            }

            TranscriptsView()
            .tabItem {
                Label("Transcripts", systemImage: "list.bullet.rectangle")
            }

            RemindersView()
            .tabItem {
                Label("Reminders", systemImage: "bell.fill")
            }
        }
        .onAppear {
            TranscriptionManager.requestPermission { granted in
                if !granted {
                    print("Speech recognition permission denied.")
                }
            }
        }
    }
}
