import SwiftUI

@main
struct SnapiApp: App {
    @StateObject private var store = AppStore()
    @AppStorage("hasSeenOnboarding") private var hasSeenOnboarding = false
    @State private var isLoggedIn = false   // ※ いまはローカル管理。後で Firebase Auth に差し替え

    var body: some Scene {
        WindowGroup {
            if !hasSeenOnboarding {
                // 初回オンボーディング
                OnboardingView {
                    hasSeenOnboarding = true
                }
            } else if !isLoggedIn {
                // サインアップ / ログイン（ダミー）
                AuthView {
                    isLoggedIn = true
                }
            } else {
                // 本編
                RootTabView()
                    .environmentObject(store)
            }
        }
    }
}
