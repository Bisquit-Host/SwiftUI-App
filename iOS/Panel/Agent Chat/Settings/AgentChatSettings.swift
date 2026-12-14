import ScrechKit

struct AgentChatSettings: View {
    @Environment(AgentChatVM.self) private var vm
    
    private var preferencesLocked: Bool {
        vm.preferencesLocked
    }
    
    var body: some View {
        @Bindable var vm = vm
        
        List {
            Section("Provider") {
                Picker("Provider", selection: $vm.provider) {
                    ForEach(vm.providerOptions, id: \.self) {
                        Text($0.title)
                            .tag($0)
                    }
                }
                .pickerStyle(.segmented)
                .disabled(preferencesLocked)
            }
            
            switch vm.provider {
            case .builtIn:
                AgentChatSponsoredSettings()
                
            case .codex:
                AgentChatCodexSettings()
                
            case .openAICompatible:
                EmptyView()
            }
            
            AgentChatOpenAIConnectionsSettings()
            
            Section {
                Toggle(isOn: $vm.webSearchEnabled) {
                    Label("Web search", systemImage: "globe")
                }
                .disabled(preferencesLocked || !vm.webSearchAvailable)
                
                Toggle(isOn: $vm.fullAccess) {
                    Label("Full access", systemImage: "exclamationmark.shield")
                }
                .disabled(preferencesLocked)
                
                NavigationLink {
                    AgentChatSkillsView()
                } label: {
                    LabeledContent {
                        Text(vm.skills.count, format: .number)
                    } label: {
                        Label("Skills", systemImage: "bolt")
                    }
                }
            } footer: {
                if !vm.webSearchAvailable {
                    Text("The included model can't search the web on this panel")
                }
            }
            
            AgentChatCustomInstructionsSettings()
            
            AgentChatPermissionSettings()
        }
        .navigationTitle("Settings")
        .toolbarTitleDisplayMode(.inline)
        // Presented from the list rather than its section: a section passes modifiers on to every row, so each row tried to present the same sheet, which dismissed the settings too
        .sheet($vm.isAddingOpenAIConnection) {
            NavigationStack {
                AgentChatOpenAIConnectionEditor(connection: nil)
            }
            .environment(vm)
        }
        .sheet(item: $vm.editedOpenAIConnection) { connection in
            NavigationStack {
                AgentChatOpenAIConnectionEditor(connection: connection)
            }
            .environment(vm)
        }
        .onChange(of: vm.provider) {
            updatePreferences()
        }
        .onChange(of: vm.webSearchEnabled) {
            updatePreferences()
        }
        .onChange(of: vm.fullAccess) {
            updatePreferences()
        }
        .onChange(of: vm.approvalPolicies) {
            updatePreferences()
        }
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                DismissButton()
            }
        }
    }
    
    private func updatePreferences() {
        Task {
            await vm.updatePreferences()
        }
    }
}

#Preview {
    NavigationStack {
        AgentChatSettings()
    }
    .darkSchemePreferred()
    .environment(AgentChatVM())
}
