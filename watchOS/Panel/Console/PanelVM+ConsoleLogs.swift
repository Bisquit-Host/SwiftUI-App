import Foundation
import Calagopus
import ANSI

extension PanelVM {
    /// watchOS blocks URLSessionWebSocketTask outside of audio streaming apps, so the console is polled over REST instead
    func fetchConsoleLogs(lines: Int = 100) async throws {
        let logs = try await CalagopusNet.client().consoleLogs(server: id, lines: lines)

        let newMessages = logs
            .split(whereSeparator: \.isNewline)
            .map {
                ANSIConverter.convertAnsiToAttributedString(String($0).replacing(">....", with: ""))
            }

        guard newMessages != messages else { return }

        messages = newMessages
    }
}
