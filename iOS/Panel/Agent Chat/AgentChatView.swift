import ScrechKit

struct AgentChatView: View {
    @State private var vm: AgentChatVM
    @State private var composerPresentation = ChatComposerPresentationState()
    @FocusState private var isComposerFocused: Bool
    @State private var transcriptOverflows = false
    @State private var composerHeight = 0.0
    @EnvironmentObject private var store: ValueStore
    @Environment(\.openURL) private var openURL
    private let showsDismissButton: Bool
    
    init(serverId: String? = nil, showsDismissButton: Bool = true) {
        self.showsDismissButton = showsDismissButton
        _vm = State(initialValue: AgentChatVM(serverId: serverId))
    }
    
    var body: some View {
        @Bindable var vm = vm
        
        VStack(spacing: 0) {
            if vm.isLoading && vm.messages.isEmpty {
                ProgressView()
                    .controlSize(.large)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else if !vm.configured && vm.provider != .codex && vm.hasLoadedStatus {
                AgentChatSetupNoticeView()
            } else if !vm.configured {
                CodexDisconnectedView(
                    hasLoadedStatus: vm.hasLoadedStatus,
                    userCode: vm.oauthStart?.userCode,
                    connectCodex: connectCodex,
                    finishOAuth: finishOAuth
                )
            } else {
                ScrollViewReader { proxy in
                    ScrollView {
                        // Eager on purpose: a lazy stack estimates the height of long, unrendered messages, which made the scroll indicator jump and resize while scrolling
                        VStack(alignment: .leading, spacing: 12) {
                            ForEach(vm.transcript) { item in
                                switch item {
                                case .message(let message):
                                    AgentChatMessageRow(message: message)
                                        .id(item.id)
                                
                                case .activity(let activities, let isLive):
                                    AgentChatActivityGroupView(activities: activities, isLive: isLive)
                                        .id(item.id)
                                }
                            }
                        
                            if vm.isCompacting {
                                Label("Summarizing the conversation", systemImage: "arrow.down.right.and.arrow.up.left")
                                    .subheadline()
                                    .foregroundStyle(.secondary)
                                    .symbolEffect(.pulse)
                            }
                        
                            if let pendingApproval = vm.pendingApproval {
                                if pendingApproval.questions.isEmpty {
                                    AgentPendingApprovalView(approval: pendingApproval)
                                } else {
                                    AgentPendingQuestionsView(questions: pendingApproval.questions)
                                        .id(pendingApproval)
                                }
                            }
                        
                            Color.clear
                                .frame(height: 1)
                                .id(Self.bottomID)
                        }
                        .padding()
                    }
#if !os(visionOS)
                    .scrollDismissesKeyboard(.interactively)
#endif
                    // The same scroll view stays in place once the first message arrives; swapping it in then left it with a stale top inset that shifted the transcript on the next tap
                    // Disabled scrolling also keeps an empty chat from being pulled to refresh
                    .scrollDisabled(isEmptyChat)
                    .overlay {
                        if isEmptyChat {
                            AgentChatEmptyView()
                                .frame(maxWidth: .infinity, maxHeight: .infinity)
                                .padding(.bottom, composerHeight)
                                .contentShape(.rect)
                                .onTapGesture {
                                    isComposerFocused = false
                                }
                                .gesture(
                                    DragGesture(minimumDistance: 20)
                                        .onEnded {
                                            if $0.translation.height > 0 {
                                                isComposerFocused = false
                                            }
                                        }
                                )
                        }
                    }
                    .onTapGesture {
                        isComposerFocused = false
                    }
                    // Messages scroll beneath the composer
                    // A content margin instead of a safe area inset keeps the last message reachable without also cutting the scroll indicator short
                    .contentMargins(.bottom, composerHeight, for: .scrollContent)
                    .overlay(alignment: .bottom) {
                        VStack(spacing: 0) {
                            if let issue = vm.codexIssue, vm.provider == .codex {
                                AgentChatCodexIssueBanner(issue: issue)
                            }

                            ChatComposer(presentation: $composerPresentation, isFocused: $isComposerFocused)
                        }
                        .onGeometryChange(for: Double.self) {
                            $0.size.height
                        } action: {
                            composerHeight = $0
                        }
                    }
                    // Floats over the transcript instead of pushing it up
                    .overlay(alignment: .bottom) {
                        AgentChatCommandMenu()
                            .padding(.bottom, composerHeight)
                            .animation(store.bigAssAnimations ? .snappy : nil, value: vm.matchingCommands)
                    }
                    .onScrollGeometryChange(for: Bool.self) {
                        $0.contentSize.height + $0.contentInsets.top + $0.contentInsets.bottom > $0.containerSize.height
                    } action: { _, overflows in
                        transcriptOverflows = overflows
                        
                        if overflows {
                            scrollToBottom(proxy)
                        }
                    }
                    .onChange(of: vm.messages) {
                        scrollToBottom(proxy)
                    }
                    .onChange(of: vm.activity) {
                        scrollToBottom(proxy)
                    }
                    .onChange(of: vm.pendingApproval) {
                        scrollToBottom(proxy)
                    }
                    .onChange(of: vm.isWaitingForMessage) {
                        scrollToBottom(proxy)
                    }
                }
            }
        }
        .overlay {
            if vm.configured && vm.provider == .codex {
                ChatComposerModelPicker(presentation: $composerPresentation)
            }
        }
        .coordinateSpace(.named("Agent chat"))
        .navigationTitle(navigationTitle)
        .toolbarTitleDisplayMode(.inline)
        .environment(vm)
        .task {
            await vm.load()
        }
        .refreshable {
            refresh()
        }
        .onChange(of: store.bigAssAnimations) {
            vm.syncAnimationState()
        }
        .onChange(of: vm.provider) {
            composerPresentation.isModelPickerPresented = false
        }
        .task(id: vm.chatID) {
            await vm.streamUpdates()
        }
        .task(id: "\(vm.phase)-\(vm.isStreamConnected)") {
            // Polling is only a fallback while the live stream is down
            while vm.shouldPoll && !vm.isStreamConnected && !Task.isCancelled {
                do {
                    try await Task.sleep(for: .seconds(3))
                } catch {
                    return
                }
                await vm.refresh()
            }
        }
        .sheet($vm.settingsPresented) {
            AgentChatSettingsSheet()
                .environment(vm)
        }
        .background {
            if store.bigAssAnimations {
                AgentChatSiriBackground(isGenerating: vm.isWaitingForMessage)
            }
        }
        .toolbar {
            if showsDismissButton {
                ToolbarItemGroup(placement: .topBarLeading) {
                    DismissButton()
                }
            }
            
            ToolbarItem(placement: .topBarTrailing) {
                Button("Settings", systemImage: "gear") {
                    vm.settingsPresented = true
                }
            }
            // Hidden in empty chats since there is nothing to start over from
            if vm.showsNewChatButton && !isEmptyChat {
#if !os(visionOS)
                ToolbarSpacer(placement: .topBarTrailing)
#endif
                ToolbarItem(placement: .topBarTrailing) {
                    AsyncButton("New Chat", systemImage: "square.and.pencil") {
                        await vm.createChat() // do not make inline
                    }
                    .disabled(vm.isCreatingChat || vm.isSending)
                }
            }
        }
        .overlay {
            if store.bigAssAnimations {
                AgentChatSiriEdgeOverlay(isGenerating: vm.isWaitingForMessage)
            }
        }
    }
    
    private func connectCodex() {
        Task {
            if let url = await vm.startCodexOAuth() {
                openURL(url)
            }
        }
    }
    
    private func finishOAuth() {
        Task {
            await vm.finishCodexOAuth()
        }
    }
    
    private func refresh() {
        Task {
            await vm.refresh()
        }
    }
    
    private static let bottomID = "Agent chat bottom"
    
    private func scrollToBottom(_ proxy: ScrollViewProxy) {
        // Scrolling a transcript shorter than the screen left it offset by the top inset until the next touch snapped it back
        guard transcriptOverflows else { return }
        guard !vm.messages.isEmpty || vm.pendingApproval != nil else { return }
        
        proxy.scrollTo(Self.bottomID, anchor: .bottom)
    }
    
    private var isEmptyChat: Bool {
        vm.transcript.isEmpty && !vm.isWaitingForMessage && !vm.isCompacting && vm.pendingApproval == nil
    }
    
    private var navigationTitle: String {
        guard vm.messages.isEmpty && !vm.isWaitingForMessage else {
            return ""
        }
        
        return String(localized: "New Chat")
    }
}

#Preview {
    NavigationStack {
        AgentChatView()
    }
    .darkSchemePreferred()
    .environmentObject(ValueStore())
}
