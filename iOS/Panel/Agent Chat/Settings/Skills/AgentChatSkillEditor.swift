import ScrechKit

struct AgentChatSkillEditor: View {
    @Environment(AgentChatVM.self) private var vm
    @Environment(\.dismiss) private var dismiss
    
    let original: AgentChatSkill?
    
    @State private var skill = AgentChatSkill()
    
    private var normalizedName: String {
        skill.name
            .trimmingCharacters(in: .whitespaces)
            .trimmingPrefix("$")
            .trimmingPrefix("/skill:")
            .lowercased()
    }
    
    private var nameTaken: Bool {
        vm.skills.contains { $0.name == normalizedName && $0.id != original?.id }
        || vm.builtInSkills.contains { $0.name == normalizedName }
    }
    
    private var canSave: Bool {
        !normalizedName.isEmpty
        && !nameTaken
        && !skill.instructions.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        && !skill.needsDescription
    }
    
    var body: some View {
        Form {
            Section {
                TextField("Name", text: $skill.name, prompt: Text("update-plugins"))
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .onChange(of: skill.name) { _, newValue in
                        let allowed = newValue.lowercased().filter { $0.isASCII && ($0.isLetter || $0.isNumber || $0 == "-" || $0 == "_") }
                        
                        if allowed != newValue {
                            skill.name = allowed
                        }
                    }
            } footer: {
                if nameTaken {
                    Text("Another skill uses this name")
                        .foregroundStyle(.red)
                } else if !normalizedName.isEmpty {
                    Text("Run it by typing $\(normalizedName) in the chat")
                }
            }
            
            Section {
                Toggle("Agent can use it", isOn: $skill.modelInvocable)
                
                TextField("When to use", text: $skill.description, prompt: Text("Example: when updating plugins on a server"), axis: .vertical)
                    .lineLimit(1...4)
            } footer: {
                Text("The agent reads this to decide when to pick the skill itself")
            }
            
            Section("Instructions") {
                TextField("Instructions", text: $skill.instructions, prompt: Text("What the agent should do when you run this skill"), axis: .vertical)
                    .lineLimit(5...20)
            }
        }
        .navigationTitle(original == nil ? "New skill" : "Edit skill")
        .toolbarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button("Cancel", systemImage: "xmark") {
                    dismiss()
                }
            }
            
            ToolbarItem(placement: .confirmationAction) {
                AsyncButton("Save", systemImage: "checkmark", action: save)
                    .disabled(!canSave || vm.preferencesLocked)
            }
        }
        .onAppear {
            if let original {
                skill = original
            }
        }
    }
    
    private func save() async {
        var saved = skill
        saved.name = normalizedName
        saved.description = skill.description.trimmingCharacters(in: .whitespacesAndNewlines)
        saved.instructions = skill.instructions.trimmingCharacters(in: .whitespacesAndNewlines)
        
        var skills = vm.skills
        
        if let index = skills.firstIndex(where: { $0.id == original?.id }) {
            skills[index] = saved
        } else {
            skills.append(saved)
        }
        
        await vm.saveSkills(skills)
        dismiss()
    }
}
