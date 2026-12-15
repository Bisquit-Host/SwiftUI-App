import Algorithms
import ScrechKit

struct CommandHistory: View {
    @Environment(ConsoleVM.self) private var vm
    
    var body: some View {
        if vm.commandHistoryLoading && vm.commandHistory.isEmpty {
            Section("Command History") {
                ProgressView()
                    .frame(maxWidth: .infinity)
            }
            
        } else if vm.commandHistory.isEmpty {
            Section("Command History") {
                Text("No command history")
                    .secondary()
            }
            
        } else {
            ForEach(daySections, id: \.day) { section in
                Section {
                    ForEach(section.commands) {
                        CommandHistoryCard($0)
                    }
                } header: {
                    Text(section.title)
                        .textCase(.none)
                }
            }
        }
    }
}

private extension CommandHistory {
    var daySections: [CommandHistoryDaySection] {
        let calendar = Calendar.current
        
        let sorted = vm.commandHistory.sorted {
            ($0.createdDate ?? .distantPast) > ($1.createdDate ?? .distantPast)
        }
        
        return sorted
            .chunked {
                guard let date = $0.createdDate else { return .distantPast }
                return calendar.startOfDay(for: date)
            }
            .map {
                CommandHistoryDaySection(day: $0, commands: Array($1))
            }
    }
}

private struct CommandHistoryDaySection {
    let day: Date
    let commands: [ConsoleCommandSnippet]
    
    var title: String {
        guard day != .distantPast else {
            return String(localized: "Unknown")
        }
        
        return day.formatted(date: .abbreviated, time: .omitted)
    }
}

#Preview {
    List {
        CommandHistory()
    }
        .darkSchemePreferred()
        .environment(ConsoleVM(""))
}
