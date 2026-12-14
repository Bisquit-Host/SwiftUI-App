import ScrechKit

struct AgentChatOpenAIConnectionsSettings: View {
    @Environment(AgentChatVM.self) private var vm
    
    var body: some View {
        Section {
            ForEach(vm.openAIConnections) { connection in
                AgentChatOpenAIConnectionRow(connection: connection)
                    .swipeActions {
                        Button("Delete", systemImage: "trash", role: .destructive) {
                            Task {
                                _ = await vm.updateOpenAIConnection(.delete(id: connection.id))
                            }
                        }
                        
                        Button("Edit", systemImage: "pencil") {
                            vm.editedOpenAIConnection = connection
                        }
                    }
                    .contextMenu {
                        Button("Edit", systemImage: "pencil") {
                            vm.editedOpenAIConnection = connection
                        }
                        
                        Button("Delete", systemImage: "trash", role: .destructive) {
                            Task {
                                _ = await vm.updateOpenAIConnection(.delete(id: connection.id))
                            }
                        }
                    }
            }
            
            Button("Add API key", systemImage: "plus") {
                vm.isAddingOpenAIConnection = true
            }
            .disabled(vm.preferencesLocked)
        } header: {
            Text("OpenAI-compatible API")
        } footer: {
            Text("Your API keys stay on the panel")
        }
    }
}
