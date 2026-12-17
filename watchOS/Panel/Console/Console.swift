import ScrechKit

struct Console: View {
    @Environment(PanelVM.self) private var vm

    @State private var isLoading = true
    @State private var errorMessage: String?

    var body: some View {
        Group {
            if isLoading && vm.messages.isEmpty {
                ProgressView()

            } else if let errorMessage, vm.messages.isEmpty {
                ContentUnavailableView(
                    "Console unavailable",
                    systemImage: "exclamationmark.triangle",
                    description: Text(errorMessage)
                )

            } else if vm.messages.isEmpty {
                ContentUnavailableView("No console output", systemImage: "apple.terminal")

            } else {
                ScrollView {
                    LazyVStack(alignment: .leading) {
                        ForEach(Array(vm.messages.enumerated()), id: \.offset) {
                            ConsoleMessage($0.element)
                        }
                    }
                    .padding(.vertical)
                }
                .defaultScrollAnchor(.bottom)
            }
        }
        .navigationTitle("Console")
        .task {
            await pollConsole()
        }
    }

    private func pollConsole() async {
        while !Task.isCancelled {
            do {
                try await vm.fetchConsoleLogs()
                errorMessage = nil
            } catch {
                guard !Task.isCancelled else { return }

                errorMessage = error.localizedDescription
            }

            isLoading = false

            try? await Task.sleep(for: .seconds(3))
        }
    }
}

#Preview {
    NavigationStack {
        Console()
    }
    .darkSchemePreferred()
    .environment(PanelVM(""))
}
