import ScrechKit

struct AgentChatSkillsView: View {
    @Environment(AgentChatVM.self) private var vm
    
    @State private var editedSkill: AgentChatSkill?
    @State private var isAddingSkill = false
    
    var body: some View {
        List {
            Section {
                if vm.skills.isEmpty {
                    ContentUnavailableView("No skills yet", systemImage: "bolt")
                }
                
                ForEach(vm.skills) { skill in
                    Button {
                        editedSkill = skill
                    } label: {
                        AgentChatSkillRow(skill: skill)
                            .foregroundStyle(.foreground)
                    }
                }
                .onDelete(perform: delete)
            } footer: {
                Text("Saved prompts you run by typing $name or /skill:name in the chat. Anything you type after the name is passed along as input")
            }
            
            if !vm.builtInSkills.isEmpty {
                Section("Built-in") {
                    ForEach(vm.builtInSkills, id: \.name) {
                        LabeledContent("$\($0.name)", value: $0.description)
                            .monospaced()
                    }
                }
            }
        }
        .navigationTitle("Skills")
        .toolbarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("New skill", systemImage: "plus") {
                    isAddingSkill = true
                }
                .disabled(vm.preferencesLocked)
            }
        }
        .sheet(isPresented: $isAddingSkill) {
            NavigationStack {
                AgentChatSkillEditor(original: nil)
            }
            .environment(vm)
        }
        .sheet(item: $editedSkill) { skill in
            NavigationStack {
                AgentChatSkillEditor(original: skill)
            }
            .environment(vm)
        }
    }
    
    private func delete(_ offsets: IndexSet) {
        var skills = vm.skills
        skills.remove(atOffsets: offsets)
        
        Task {
            await vm.saveSkills(skills)
        }
    }
}

#Preview {
    NavigationStack {
        AgentChatSkillsView()
    }
    .darkSchemePreferred()
    .environment(AgentChatVM())
}
