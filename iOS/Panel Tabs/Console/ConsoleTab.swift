import ScrechKit

struct ConsoleTab: View {
    @Environment(ConsoleVM.self) private var vm
    @Environment(PanelVM.self) private var panelVM
    @EnvironmentObject private var store: ValueStore
    @Environment(\.agentChatPresented) private var agentChatPresented
    @Environment(\.panelAIAgentEnabled) private var isAIAgentEnabled
    
    @FocusState private var isCommandFocused: Bool
    
    private let id: String
    
    init(_ id: String) {
        self.id = id
    }
    
    var body: some View {
        @Bindable var vm = vm
        @Bindable var panelVM = panelVM
        
        ZStack {
            Group {
                if store.consoleMessengerDesign {
                    ConsoleMessengerView()
                } else {
                    ConsoleView()
                }
            }
            .opacity(showsLoading ? 0 : 1)
            
            ProgressView()
                .opacity(showsLoading ? 1 : 0)
            
            emptyView
                .opacity(showsEmptyView ? 1 : 0)
                .allowsHitTesting(showsEmptyView)
        }
        .scrollDismissesKeyboard(.interactively)
        .contentShape(.rect)
        .onTapGesture {
            isCommandFocused = false
        }
        // Covers the loading and empty states, which have nothing to scroll
        .gesture(
            DragGesture(minimumDistance: 20)
                .onEnded {
                    if $0.translation.height > 0 {
                        isCommandFocused = false
                    }
                }
        )
        // Console output scrolls beneath the floating input bar while the inset keeps the last line reachable
        .safeAreaInset(edge: .bottom, spacing: 0) {
            ConsoleClassicInputBar(isFocused: $isCommandFocused, sendCommand: sendCommand)
        }
        .task {
            vm.fontSize = store.consoleFontSize
            
            //            Task {
            //                try await Task.sleep(for: .seconds(4))
            //
            //                panelVM.measure()
            //            }
        }
        .onDisappear {
            store.consoleFontSize = vm.fontSize
        }
        .alert("Are you sure you want to perform the Kill action?", isPresented: $vm.alertKill) {
            AsyncButton("Kill", role: .destructive) {
                await panelVM.changePower(.kill)
            }
        }
        .sheet($vm.inspectorPresented) {
            NavigationStack {
                ConsoleInspector()
            }
        }
        .toolbar {
            PanelToolbarItem(placement: .topBarTrailing) {
                SFButton("slider.horizontal.3") {
                    vm.inspectorPresented = true
                }
            }
            
            if isAIAgentEnabled {
                ToolbarSpacer(placement: .topBarTrailing)
                
                PanelToolbarItem(placement: .topBarTrailing) {
                    AgentChatButton(agentChatPresented)
                }
            }
        }
    }
    
    private var showsLoading: Bool {
        panelVM.isConsoleLoading
    }
    
    private var showsEmptyView: Bool {
        !panelVM.isConsoleLoading && panelVM.searchedMessages.isEmpty
    }
    
    @ViewBuilder
    private var emptyView: some View {
        if panelVM.searchRule.isEmpty {
            ContentUnavailableView("Console is empty", systemImage: "apple.terminal")
        } else {
            ContentUnavailableView.search(text: panelVM.searchRule)
        }
    }
    
    private func sendCommand() {
        vm.command = vm.command.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !vm.command.isEmpty else { return }
        
        Task {
            await vm.sendCommand()
        }
    }
}

#Preview {
    ConsoleTab("")
        .darkSchemePreferred()
        .environment(PanelVM(""))
        .environment(ConsoleVM(""))
        .environmentObject(ValueStore())
}
