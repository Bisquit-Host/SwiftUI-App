import SwiftUI

struct CommandHistoryCard: View {
    @Environment(ConsoleVM.self) private var vm
    
    private let command: ConsoleCommandSnippet
    
    init(_ command: ConsoleCommandSnippet) {
        self.command = command
    }
    
    var body: some View {
        Button {
            vm.useHistoryCommand(command.command)
        } label: {
            HStack {
                LogCardImage(command.avatar, username: command.username)
                
                VStack(alignment: .leading) {
                    Text(command.command)
                        .monospaced()
                    
                    Text(command.name)
                        .secondary()
                }
                
                if let createdDate = command.createdDate {
                    Spacer()
                    
                    Text(createdDate, format: .dateTime.hour().minute())
                        .monospacedDigit()
                        .secondary()
                        .footnote()
                }
            }
            .foregroundStyle(.foreground)
        }
    }
}

//#Preview {
//    CommandHistoryCard()
//        .environment(ConsoleVM())
//}
