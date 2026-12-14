import ScrechKit
import Calagopus

struct AgentMCPAuthorizationView: View {
    @Environment(AgentMCPAuthorizationVM.self) private var vm
    @Environment(\.openURL) private var openURL
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        VStack(spacing: 24) {
            VStack(spacing: 12) {
                Image(systemName: "powerplug.portrait")
                    .largeTitle()
                    .foregroundStyle(.orange.gradient)
                    .symbolEffect(.bounce, value: vm.request?.clientName)
                
                Text("Connect to your panel")
                    .title2()
                    .bold()
                
                Group {
                    if let request = vm.request {
                        Text("\(request.clientName) wants to operate your game servers through Server Agent")
                    } else if vm.errorMessage == nil {
                        Text("Checking the authorization request")
                    }
                }
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
            }
            
            if vm.request != nil {
                VStack(alignment: .leading, spacing: 16) {
                    Label {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Requested access")
                                .bold()
                            
                            Text("Use Server Agent tools as your panel account, including any server you can access")
                                .footnote()
                                .foregroundStyle(.secondary)
                        }
                    } icon: {
                        Image(systemName: "wrench.and.screwdriver")
                            .foregroundStyle(.blue)
                    }
                    
                    if !vm.panelHost.isEmpty {
                        Label {
                            VStack(alignment: .leading, spacing: 2) {
                                Text("Account")
                                    .bold()
                                
                                Text("Signed in on \(vm.panelHost)")
                                    .footnote()
                                    .foregroundStyle(.secondary)
                            }
                        } icon: {
                            Image(systemName: "person.crop.circle")
                                .foregroundStyle(.teal)
                        }
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding()
                .background(.regularMaterial, in: .rect(cornerRadius: 16))
            } else if vm.errorMessage == nil {
                ProgressView()
            }
            
            if let errorMessage = vm.errorMessage {
                Label(errorMessage, systemImage: "exclamationmark.triangle")
                    .footnote()
                    .foregroundStyle(.red)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            
            Spacer(minLength: 0)
            
            VStack(spacing: 12) {
                AsyncButton {
                    await finish(.approve)
                } label: {
                    Text("Authorize")
                        .bold()
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 6)
                }
                .buttonStyle(.borderedProminent)
                .disabled(vm.request == nil || vm.submitting != nil)
                
                AsyncButton(role: .destructive) {
                    await finish(.deny)
                } label: {
                    Text("Deny")
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 6)
                }
                .buttonStyle(.bordered)
                .disabled(vm.request == nil || vm.submitting != nil)
            }
        }
        .padding()
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button("Cancel", systemImage: "xmark") {
                    vm.cancel()
                    dismiss()
                }
            }
        }
        .interactiveDismissDisabled(vm.submitting != nil)
    }
    
    private func finish(_ decision: AgentMCPAuthorizationDecision) async {
        guard let redirectURL = await vm.finish(decision) else { return }
        
        openURL(redirectURL)
    }
}
