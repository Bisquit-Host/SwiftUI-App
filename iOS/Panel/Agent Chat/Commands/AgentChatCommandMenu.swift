import ScrechKit

struct AgentChatCommandMenu: View {
    @Environment(AgentChatVM.self) private var vm
    @State private var contentHeight = 0.0
    
    var body: some View {
        let commands = vm.matchingCommands
        
        if !commands.isEmpty {
            ScrollView {
                VStack(spacing: 0) {
                    ForEach(commands) { command in
                        Button {
                            Task {
                                await vm.select(command)
                            }
                        } label: {
                            AgentChatCommandRow(command: command)
                        }
                        .buttonStyle(.plain)
                        .disabled(command.action == .compact && !vm.canCompact)
                    }
                }
                .padding(6)
                .onGeometryChange(for: Double.self) {
                    $0.size.height
                } action: {
                    contentHeight = $0
                }
            }
            .scrollBounceBehavior(.basedOnSize)
            // Flexible instead of fixed size, so on short screens with the keyboard up the stack shrinks it to share space with the transcript rather than pushing it under the navigation bar
            .frame(maxHeight: min(contentHeight, 280))
            // Keeps rows that scroll past the edge inside the glass panel
            .clipShape(.rect(cornerRadius: 20))
#if os(visionOS)
            .background(.regularMaterial, in: .rect(cornerRadius: 20))
#else
            .glassEffect(in: .rect(cornerRadius: 20))
#endif
            .padding(.horizontal)
            .transition(.move(edge: .bottom).combined(with: .opacity))
        }
    }
}
