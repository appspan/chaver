import SwiftUI

@main
struct ChaverApp: App {
    @State private var audioManager = AudioRecorderManager()
    @State private var memoStore = MemoStore()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(audioManager)
                .environment(memoStore)
        }
    }
}
