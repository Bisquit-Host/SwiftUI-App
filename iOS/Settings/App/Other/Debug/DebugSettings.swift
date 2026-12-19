import SwiftUI
import Calagopus

struct DebugSettings: View {
    @EnvironmentObject private var store: ValueStore
    @State private var confetti = ConfettiVM()
    
    @State private var updateSheet = false
#if os(iOS)
    @State private var introCover = false
#endif
    @State private var twoFASheet: DebugTwoFASheet?
    
    var body: some View {
        List {
            DebugSettingsAppVersion()
            DebugSettingsDeviceAndSystem()
            
            Section {
                Toggle("Dev mode", isOn: $store.devMode)
#if os(iOS)
                Toggle("Hide status bar", isOn: $store.hideStatusBar)
#endif
                Toggle("Hide server names", isOn: $store.hideServerNames)
            }
            
            DebugSettingsPushNotifications()
            DebugSettingsSystemAlerts()
            DebugSettingsAttesterCheck()
            DebugSettingsTips()
            DebugSettingsTwoFAView(sheet: $twoFASheet)

#if DEBUG
            Section("Billing") {
                Toggle(isOn: $store.overrideBillingBalance) {
                    Text("Override balance")
                    Text("Displays 64,16 € as the balance")
                }
            }
#endif
            
            Section("Updates") {
                Button("Present update sheet", systemImage: "arrow.down.circle") {
                    updateSheet = true
                }
            }
            
#if os(iOS)
            Section("Intro") {
                Button("Present intro", systemImage: "sparkles") {
                    introCover = true
                }
            }
#endif
            
            Section("Cache") {
                NavigationLink {
                    CacheList()
                } label: {
                    Label("View cache", systemImage: "internaldrive")
                }
            }
            
            Section {
                Button("Clear all cookies", action: clearAllCookies)
            }
            
            Section {
                Button("Spawn confetti", action: confetti.launchConfetti)
                    .disabled(!store.bigAssAnimations)
            } header: {
                Text("Effects")
            } footer: {
                if !store.bigAssAnimations {
                    Text("Animations are disabled")
                }
            }
            
            Section("Metrics") {
                Toggle("Save metrics", isOn: $store.saveMetrics)
                
                NavigationLink {
                    MetricList()
                } label: {
                    Label("Saved metrics", systemImage: "doc.text.magnifyingglass")
                }
            }
            
            DebugSettingsFooter()
        }
        .navigationTitle("Debug")
        .scrollIndicators(.never)
        .overlay {
            ConfettiOverlay()
                .environment(confetti)
        }
        .sheet(item: $twoFASheet) {
            DebugTwoFAPreviewView(sheet: $0)
        }
        .fullScreenCover($updateSheet) {
            UpdateSheet()
        }
#if os(iOS)
        .fullScreenCover($introCover) {
            Intro()
        }
#endif
    }
}

#Preview {
    NavigationStack {
        DebugSettings()
    }
    .darkSchemePreferred()
    .environmentObject(ValueStore())
}
