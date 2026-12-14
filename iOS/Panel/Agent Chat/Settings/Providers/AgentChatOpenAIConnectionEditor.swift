import ScrechKit

struct AgentChatOpenAIConnectionEditor: View {
    @Environment(AgentChatVM.self) private var vm
    @Environment(\.dismiss) private var dismiss
    
    let connection: AgentChatOpenAIConnection?
    
    @State private var name = ""
    @State private var baseURL = ""
    @State private var model = ""
    @State private var apiKey = ""
    
    private var canSave: Bool {
        connection != nil || !apiKey.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }
    
    var body: some View {
        Form {
            Section {
                TextField("Name", text: $name, prompt: Text("OpenRouter"))
                
                SecureField("API key", text: $apiKey, prompt: Text(connection == nil ? "sk-..." : "Leave blank to keep the stored key"))
                    .textContentType(.password)
            }
            
            Section {
                TextField("Endpoint URL", text: $baseURL, prompt: Text(vm.openAIBaseURLDefault.isEmpty ? "https://" : vm.openAIBaseURLDefault))
                    .keyboardType(.URL)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                
                TextField("Model", text: $model, prompt: Text(vm.openAIModelDefault))
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
            } footer: {
                Text("Leave these blank to use the defaults")
            }
        }
        .navigationTitle(connection == nil ? "New API connection" : "Edit API connection")
        .toolbarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button("Cancel", systemImage: "xmark") {
                    dismiss()
                }
            }
            
            ToolbarItem(placement: .confirmationAction) {
                AsyncButton("Save", systemImage: "checkmark", action: save)
                    .disabled(!canSave || vm.isUpdatingConnection)
            }
        }
        .onAppear {
            guard let connection else { return }
            
            name = connection.name
            baseURL = connection.baseURL
            model = connection.model
        }
    }
    
    private func save() async {
        let trimmedKey = apiKey.trimmingCharacters(in: .whitespacesAndNewlines)
        
        // The first connection is taken into use when nothing else works yet
        let selectsProvider = connection == nil && vm.openAIConnections.isEmpty && !vm.configured
        
        let saved = await vm.updateOpenAIConnection(
            .save(
                id: connection?.id,
                name: name.trimmingCharacters(in: .whitespacesAndNewlines),
                baseURL: baseURL.trimmingCharacters(in: .whitespacesAndNewlines),
                model: model.trimmingCharacters(in: .whitespacesAndNewlines),
                apiKey: trimmedKey.isEmpty ? nil : trimmedKey
            ),
            selectProvider: selectsProvider
        )
        
        if saved {
            dismiss()
        }
    }
}
