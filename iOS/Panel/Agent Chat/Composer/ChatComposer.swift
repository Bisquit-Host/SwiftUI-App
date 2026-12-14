import ScrechKit

struct ChatComposer: View {
    @Environment(AgentChatVM.self) private var vm
    @Binding var presentation: ChatComposerPresentationState
    var isFocused: FocusState<Bool>.Binding
    
    private var hasContent: Bool {
        !vm.message.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || !vm.pendingImages.isEmpty
    }
    
    private var isAnswering: Bool {
        vm.pendingApproval?.questions.isEmpty == false
    }
    
    private var placeholder: LocalizedStringKey {
        if isAnswering {
            "Or reply in your own words"
        } else if vm.pendingApproval != nil {
            "Optional: tell the agent what to do instead"
        } else if vm.isRunning {
            "Send to the running agent"
        } else if vm.provider == .codex {
            "Ask Codex"
        } else {
            "Ask about any of your servers"
        }
    }
    
    private var showsImagePicker: Bool {
        vm.imagesSupported && vm.pendingApproval == nil
    }
    
    private var inputDisabled: Bool {
        vm.isSending || vm.isCompacting || vm.isResolvingApproval
    }
    
    var body: some View {
        @Bindable var vm = vm
        
        VStack {
            AgentChatQueuedMessages()
            
            AgentChatImagePreviews(disabled: inputDisabled)
            
            TextField(placeholder, text: $vm.message)
                .onSubmit(submit)
                .frame(minHeight: 35)
                .padding(.horizontal, 10)
                .focused(isFocused)
                .submitLabel(.send)
                .disabled(inputDisabled)
                .onChange(of: vm.message) { _, newValue in
                    if newValue != vm.dismissedCommand {
                        vm.dismissedCommand = nil
                    }
                }
            
            HStack {
                if showsImagePicker {
                    AgentChatImagePicker(disabled: inputDisabled)
                }
                
                if vm.fullAccess {
                    Image(systemName: "exclamationmark.shield")
                        // Lines up with the text field when the paperclip isn't there
                        .padding(.leading, showsImagePicker ? 0 : 10)
                        .foregroundStyle(.orange)
                        .accessibilityLabel("Full access")
                }
                
                Spacer()
                
                if vm.pendingApproval == nil {
                    if vm.provider == .builtIn {
                        ChatComposerBuiltInModelPicker()
                    } else if vm.provider == .codex {
                        ChatComposerModelPickerAnchor(presentation: $presentation)
                    }
                }
                
                if isAnswering {
                    AsyncButton("Send reply", systemImage: "arrow.up.circle.fill", action: vm.sendMessage)
                        .frame(35)
                        .title()
                        .contentShape(.rect)
                        .labelStyle(.iconOnly)
                        .foregroundStyle(hasContent ? .primary : .secondary)
                        .disabled(!hasContent || inputDisabled)
                } else if vm.pendingApproval != nil {
                    EmptyView()
                } else if vm.isRunning || vm.isSending {
                    if hasContent {
                        AsyncButton("Send to the running agent", systemImage: "arrow.up.circle", action: vm.sendMessage)
                            .frame(35)
                            .title()
                            .contentShape(.rect)
                            .labelStyle(.iconOnly)
                            .disabled(vm.isSending)
                    }
                    
                    AsyncButton("Stop", systemImage: "stop.circle.fill", role: .destructive, action: vm.stop)
                        .frame(35)
                        .title()
                        .contentShape(.rect)
                        .labelStyle(.iconOnly)
                        .foregroundStyle(.red)
                } else {
                    AsyncButton("Send", systemImage: "arrow.up.circle.fill", action: vm.sendMessage)
                        .frame(35)
                        .title()
                        .contentShape(.rect)
                        .labelStyle(.iconOnly)
                        .foregroundStyle(hasContent ? .primary : .secondary)
                        .disabled(!hasContent || inputDisabled)
                }
            }
            // Keeps the composer the same height while an approval hides the buttons
            .frame(minHeight: 35)
        }
        .padding(5)
#if !os(visionOS)
        .glassEffect(in: .rect(cornerRadius: 16))
#endif
        .padding()
        .onGeometryChange(for: CGRect.self) {
            $0.frame(in: .named("Agent chat"))
        } action: {
            presentation.composerFrame = $0
        }
        .task(id: vm.chatID) {
            // Keep the keyboard down when opening an existing conversation so the transcript stays visible
            isFocused.wrappedValue = !vm.hasConversation
        }
        .onChange(of: vm.settingsPresented) { _, presented in
            guard presented else { return }
            
            // Otherwise focus is restored when settings closes, covering the conversation opened from history with the keyboard
            isFocused.wrappedValue = false
        }
    }
    
    private func submit() {
        if let command = vm.matchingCommands.first {
            Task {
                await vm.select(command)
            }
            
            return
        }
        
        Task {
            await vm.sendMessage()
        }
    }
}
