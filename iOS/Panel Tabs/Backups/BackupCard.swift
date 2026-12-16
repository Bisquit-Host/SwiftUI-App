import ScrechKit
import Calagopus

struct BackupCard: View {
    @Environment(BackupVM.self) private var vm
    @State private var cardVM: BackupCardVM
    @State private var sheetDetails = false
    @ScaledMetric(relativeTo: .title2) private var iconWidth = 32
    
    private let id: String
    private let backup: CalagopusServerBackup
    private let isSystem: Bool
    
    init(_ id: String, _ backup: CalagopusServerBackup, isSystem: Bool = false) {
        self.id = id
        self.backup = backup
        self.isSystem = isSystem
        self.cardVM = BackupCardVM(id)
    }
    
    var body: some View {
        let isDeleting = vm.isDeleting(backup)
        
        Button {
            sheetDetails = true
        } label: {
            HStack {
                Group {
                    if backup.deletionStatus == .failed {
                        Image(systemName: "exclamationmark.triangle")
                            .title2(.semibold)
                            .foregroundStyle(.red)
                        
                    } else if backup.completed != nil, !isDeleting {
                        Image(systemName: vm.symbol(for: backup))
                            .title2(.semibold)
                        
                    } else {
                        ZStack {
                            ProgressView()

                            Image(systemName: vm.symbol(for: backup))
                                .title2(.semibold)
                                .opacity(0)
                        }
                    }
                }
                .frame(width: iconWidth)
                
                VStack(alignment: .leading) {
                    Text(backup.name)
                        .headline()
                        .lineLimit(1)
#if os(iOS)
                        .minimumScaleFactor(0.75)
                        .scaledToFit()
#endif
                    HStack(spacing: 4) {
                        if backup.isLocked {
                            Image(systemName: "lock")
                                .foregroundStyle(.orange)
                        }
                        
                        if isDeleting {
                            Text("Deleting…")
                            
                        } else if backup.deletionStatus == .failed {
                            Text("Deletion failed")
                                .foregroundStyle(.red)
                            
                        } else {
                            Text(timeSinceISO(backup.created))
                                .secondary()
                        }
                    }
                    .footnote()
                    .animation(.default, value: backup.isLocked)
                }
                
                Spacer()
                
                Text(formatBytes(backup.bytes))
                    .footnote()
                    .secondary()
                    .minimumScaleFactor(0.5)
                    .lineLimit(1)
                
            }
            .foregroundStyle(.foreground)
        }
        .accessibilityIdentifier("backupCard")
        .safariCover($cardVM.showSafari, url: cardVM.url)
        .sheet($sheetDetails) {
            NavigationStack {
                BackupDetailsSheet(id, backup, isSystem: isSystem)
            }
            .environment(vm)
        }
        .swipeActions {
            if !isSystem {
                AsyncButton(role: .destructive, action: delete) {
                    Image(systemName: "trash")
                }
                .disabled(isDeleting || backup.isLocked)
                
                AsyncButton(action: toggleLock) {
                    Image(systemName: backup.isLocked ? "lock.open" : "lock")
                        .tint(backup.isLocked ? .orange : .green)
                }
                .disabled(isDeleting)
            }
        }
        .contextMenu {
            Button("Details", systemImage: "info.circle") {
                sheetDetails = true
            }
            
            BackupContextMenu(backup: backup, isSystem: isSystem)
                .environment(vm)
                .environment(cardVM)
        }
    }
    
    private func delete() async {
        guard !vm.isDeleting(backup), !backup.isLocked else {
            return
        }
        
        await vm.deleteBackup(backup.uuid)
    }
    
    private func toggleLock() async {
        guard !vm.isDeleting(backup) else {
            return
        }
        
        await vm.toggleBackupLock(backup.uuid)
    }
}

#Preview {
    List {
        BackupCard("", PreviewProp.backupAttributes)
    }
    .darkSchemePreferred()
    .environment(BackupVM(""))
}
