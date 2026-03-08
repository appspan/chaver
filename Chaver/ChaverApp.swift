import SwiftUI

@main
struct ChaverApp: App {
    @State private var audioManager = AudioRecorderManager()
    @State private var memoStore = MemoStore()
    @State private var reminderStore = ReminderStore()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(audioManager)
                .environment(memoStore)
                .environment(reminderStore)
                .onAppear {
                    ReminderManager.requestPermission()
                }
        }
    }
}
