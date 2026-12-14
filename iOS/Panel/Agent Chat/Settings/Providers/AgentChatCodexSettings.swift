import ScrechKit

struct AgentChatCodexSettings: View {
    @Environment(AgentChatVM.self) private var vm
    @Environment(\.openURL) private var openURL
    
    private var needsLogin: Bool {
        !vm.codexConnected || vm.codexIssue == .authRequired
    }
    
    private var status: String {
        if let issue = vm.codexIssue {
            return issue.title
        }
        
        return vm.codexConnected ? String(localized: "Connected") : String(localized: "Not connected")
    }
    
    var body: some View {
        Section {
            LabeledContent("Status") {
                Text(status)
                    .foregroundStyle(vm.codexIssue == nil && vm.codexConnected ? .green : .orange)
            }
            
            if needsLogin {
                AsyncButton("Sign in with OpenAI", systemImage: "person.badge.key") {
                    if let url = await vm.startCodexOAuth() {
                        openURL(url)
                    }
                }
            }
            
            if let oauthStart = vm.oauthStart, needsLogin {
                LabeledContent("Device code") {
                    Text(oauthStart.userCode)
                        .monospaced()
                        .bold()
                        .textSelection(.enabled)
                }
                
                AsyncButton("Finish sign-in", systemImage: "checkmark", action: vm.finishCodexOAuth)
            }
            
            if vm.codexConnected && vm.codexContextWindowMax > vm.codexContextWindowDefault {
                AgentChatContextWindowSlider()
            }
            
            if vm.codexConnected {
                AsyncButton("Log out", role: .destructive, action: vm.logoutCodexIntegration)
                    .foregroundStyle(.red)
                    .disabled(vm.preferencesLocked)
            }
        } header: {
            Text("ChatGPT Subscription")
        } footer: {
            if let issue = vm.codexIssue {
                Text(issue.detail)
            } else if needsLogin {
                Text("Sign in with OpenAI from any browser, enter the device code, then return here to finish")
            }
        }
    }
}

#Preview {
    List {
        AgentChatCodexSettings()
    }
    .darkSchemePreferred()
    .environment(AgentChatVM())
}
