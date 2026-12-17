import ScrechKit
import BisquitoNet

struct ProtectionProfileEditor: View {
    @Environment(VDSProtectionVM.self) private var vm
    @Environment(\.dismiss) private var dismiss
    
    private let profile: VDSProtectionProfile?
    
    init(_ profile: VDSProtectionProfile? = nil) {
        self.profile = profile
        _presetID = State(initialValue: profile?.presetId ?? 0)
        _protocolSelection = State(initialValue: profile?.`protocol` ?? .tcp)
        _notesText = State(initialValue: profile?.notes ?? "")
        _singlePort = State(initialValue: profile?.minDstPort == profile?.maxDstPort && profile?.minDstPort != nil)
        _minPortText = State(initialValue: profile?.minDstPort.map(String.init) ?? "")
        _maxPortText = State(initialValue: profile?.maxDstPort.map(String.init) ?? "")
    }
    
    @State private var presetID = 0
    @State private var protocolSelection: VDSProtectionProtocol = .tcp
    @State private var notesText = ""
    @State private var singlePort = false
    @State private var minPortText = ""
    @State private var maxPortText = ""
    
    private var selectedProtocolPresets: [VDSProtectionPreset] {
        vm.presets.filter {
            $0.`protocol` == protocolSelection
        }
    }
    
    private var showPortFields: Bool {
        protocolSelection == .tcp || protocolSelection == .udp
    }
    
    private var title: LocalizedStringKey {
        profile == nil ? "New Profile" : "Edit Profile"
    }
    
    private var actionTitle: LocalizedStringKey {
        profile == nil ? "Create Profile" : "Save Changes"
    }
    
    var body: some View {
        ScrollView {
            ProtectionProfileEditorPresetSection($presetID, selectedProtocolPresets: selectedProtocolPresets)
            
            ServiceSectionCard("Protocol") {
                Picker("Protocol", selection: $protocolSelection) {
                    ForEach(VDSProtectionProtocol.allCases) {
                        Text($0.rawValue)
                            .tag($0)
                    }
                }
                .pickerStyle(.segmented)
                
                Toggle("Single port", isOn: $singlePort)
                
                if showPortFields {
                    if singlePort {
                        PortField("Port (1–65535)", text: $minPortText)
                            .onChange(of: minPortText) { _, newValue in
                                maxPortText = newValue
                            }
                    } else {
                        HStack(spacing: 10) {
                            PortField("Min port (1–65535)", text: $minPortText)
                            PortField("Max port (1–65535)", text: $maxPortText)
                        }
                    }
                } else {
                    Text("Ports not applicable for \(protocolSelection.rawValue)")
                        .footnote()
                        .secondary()
                }
                
                TextField("Notes (optional)", text: $notesText, axis: .vertical)
                    .textInputAutocapitalization(.sentences)
            }
        }
        .navigationTitle(title)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button("Cancel", systemImage: "xmark") {
                    dismiss()
                }
            }
            
            ToolbarItem(placement: .confirmationAction) {
                AsyncButton(actionTitle, systemImage: "checkmark", action: save)
                    .disabled(vm.isPerformingAction || presetID == 0)
                    .labelStyle(.iconOnly)
            }
        }
        .scenePadding(.horizontal)
        .scrollIndicators(.never)
        .onAppear {
            if vm.presets.contains(where: { $0.id == presetID }) {
                return
            }
            
            selectInitialPreset(from: vm.presets)
        }
        .onChange(of: vm.presets) { _, newPresets in
            if newPresets.contains(where: { $0.id == presetID }) {
                return
            }
            
            selectInitialPreset(from: newPresets)
        }
        .onChange(of: presetID) { _, newValue in
            if let preset = vm.presets.first(where: { $0.id == newValue }) {
                protocolSelection = preset.`protocol`
                applyDefaultPortsIfNeeded(for: preset.`protocol`)
            }
        }
        .onChange(of: protocolSelection) { _, newProto in
            presetID = selectedProtocolPresets.first?.id ?? 0
            
            if newProto == .tcp || newProto == .udp {
                applyDefaultPortsIfNeeded(for: newProto)
            } else {
                minPortText = ""
                maxPortText = ""
            }
        }
    }
    
    private func save() async {
        guard let input = makeInput() else { return }
        
        if let profile {
            await vm.updateProfile(profile.id, input: input)
        } else {
            await vm.createProfile(input)
        }
        
        dismiss()
    }
    
    private func makeInput() -> VDSProtectionProfileInput? {
        var input = VDSProtectionProfileInput(presetId: presetID, protocol: protocolSelection, minPort: nil, maxPort: nil, notes: nil)
        
        if protocolSelection == .tcp || protocolSelection == .udp {
            if let minPort = parsePort(minPortText) {
                input.minPort = minPort
                
            } else if !minPortText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                SystemAlert.error("Invalid min port")
                return nil
            }
            
            if let maxPort = parsePort(maxPortText) {
                input.maxPort = maxPort
                
            } else if !maxPortText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                SystemAlert.error("Invalid max port")
                return nil
            }
            
            let min = input.minPort ?? 1
            let max = input.maxPort ?? 65535
            
            if min > max {
                SystemAlert.error("Min port must be less than or equal to max port")
                return nil
            }
            
            input.minPort = min
            input.maxPort = max
        }
        
        let trimmedNotes = notesText.trimmingCharacters(in: .whitespacesAndNewlines)
        
        if !trimmedNotes.isEmpty {
            input.notes = trimmedNotes
        }
        
        return input
    }
    
    private func parsePort(_ text: String) -> Int? {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, let value = Int(trimmed), (1...65535).contains(value) else { return nil }
        
        return value
    }
    
    private func applyDefaultPortsIfNeeded(for proto: VDSProtectionProtocol) {
        guard proto == .tcp || proto == .udp else { return }
        
        if minPortText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            minPortText = "1"
        }
        
        if maxPortText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            maxPortText = "65535"
        }
    }
    
    private func selectInitialPreset(from presets: [VDSProtectionPreset]) {
        if let tcpPreset = presets.first(where: { $0.`protocol` == .tcp }) {
            presetID = tcpPreset.id
            protocolSelection = .tcp
            applyDefaultPortsIfNeeded(for: .tcp)
            return
        }
        
        if let first = presets.first {
            presetID = first.id
            protocolSelection = first.`protocol`
            applyDefaultPortsIfNeeded(for: first.`protocol`)
        }
    }
}

private struct PortField: View {
    private let title: LocalizedStringKey
    @Binding private var text: String
    
    init(_ title: LocalizedStringKey, text: Binding<String>) {
        self.title = title
        _text = text
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .caption()
                .foregroundStyle(.secondary)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
            
            TextField(title, text: $text)
                .keyboardType(.numberPad)
                .textInputAutocapitalization(.never)
                .monospacedDigit()
                .limitInputLength($text, length: 5)
                .padding(.horizontal, 12)
                .padding(.vertical, 10)
                .background(.fill.tertiary, in: .rect(cornerRadius: 12))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

#Preview {
    ProtectionProfileEditor()
        .environment(VDSProtectionVM())
        .environmentObject(ValueStore())
        .darkSchemePreferred()
}
