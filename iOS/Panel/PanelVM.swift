import SwiftUI
import Calagopus
import ANSI

struct UsageSample: Identifiable, Equatable {
    let id: Int
    let timestamp: Date
    let value: Double
}

@Observable
final class PanelVM {
    private let id: String
    
    init(_ id: String) {
        self.id = id
    }
    
    // Toolbar
    var sheetSettings = false
    
    var searchRule = ""
    var cpuUsage = 0.0
    var ramUsage = 0.0
    var diskUsage = 0.0
    private var nextSampleId = 0
    private let historyLimit = 60
    private(set) var cpuHistory: [UsageSample] = []
    private(set) var ramHistory: [UsageSample] = []
    private(set) var diskHistory: [UsageSample] = []
    
    private(set) var server: CalagopusServer? = nil
    private(set) var serverState: ServerState = .unknown
    private(set) var uptime = 0
    private(set) var stateColor: Color = .primary
    
    var updateBackups: (() async -> Void)? = nil
    
    private let websocket = Websocket()
    
    var messages: [AttributedString] = []
    /// Only true while nothing is displayed yet; visibility of the console content depends on this flag alone,
    /// so the fade isn't skipped by the non-animated history swap
    private(set) var isConsoleLoading = true
    
    /// Console history replayed after (re)connecting is collected here and swapped in at once,
    /// so already displayed output doesn't disappear or get duplicated
    private var pendingHistory: [AttributedString]? = nil
    private var historyCommitTask: Task<Void, Never>? = nil
    //#if DEBUG
    //    var rawMessages: [String] = []
    //#endif
    var searchedMessages: [AttributedString] {
        if searchRule.isEmpty {
            messages
        } else {
            messages.filter {
                String(describing: $0).localizedStandardContains(searchRule)
            }
        }
    }
    
    //    func measure() {
    //        let start = Date()
    //
    //        for message in rawMessages {
    //            let _ = ANSIConverter.convertAnsiToAttributedString(message)
    //        }
    //
    //        let diff = Date().timeIntervalSince(start)
    //        Logger().info("Seconds to process: \(diff)")
    //    }
    
    func changePower(_ signal: CalagopusServerPowerAction) async {
        await CalagopusNet.powerSignal(id, do: signal)
    }
    
    func fetchServerDetails() async {
        do {
            server = try await CalagopusNet.client().server(id: id)
        } catch {
            SystemAlert.error(error)
        }
    }

    func consoleDetails() async -> CalagopusWebSocketDetails? {
        do {
            return try await CalagopusNet.client().websocket(server: id)
        } catch {
            SystemAlert.error(error)
            return nil
        }
    }
    
    func connectConsole() async {
        guard let data = await consoleDetails() else {
            withAnimation(.smooth) {
                isConsoleLoading = false
            }
            
            return
        }
        
        connectWebSocket(data)
    }
    
    func connectWebSocket(_ data: CalagopusWebSocketDetails) {
        guard let url = URL(string: data.url) else {
            isConsoleLoading = false
            SystemAlert.error(CalagopusError.invalidURL(data.url))
            return
        }
        
        // Already displayed output stays visible while the history is replayed
        isConsoleLoading = messages.isEmpty
        pendingHistory = []
        scheduleHistoryCommit(after: .seconds(3))
        
        websocket.connect(to: url, token: data.token) {
            await self.appendMessage($0)
        } onError: { [weak self] error in
            self?.discardPendingHistory()
            SystemAlert.error(error)
        }
    }
    
    func disconnectWebSocket() {
        websocket.disconnect()
        discardPendingHistory()
    }
    
    func appendMessage(_ message: String) async {
        guard let jsonData = message.data(using: .utf8) else { return }
        
        do {
            let message = try BigAssDecoder.decode(WebsocketMessage.self, from: jsonData)
            
            if let status = message.serverStatus {
                Logger().info("Server status: \(status)")
                
                var state: ServerState
                
                switch status {
                case "starting":
                    state = .starting
                    stateColor = .yellow
                    
                case "running":
                    state = .running
                    stateColor = .green
                    
                case "stopping":
                    state = .stopping
                    stateColor = .yellow
                    
                case "offline":
                    state = .offline
                    stateColor = .red
                    
                default:
                    state = .unknown
                    stateColor = .primary
                }
                
                serverState = state
                
            } else if let consoleOutput = message.consoleOutput {
                Logger().info("Console output: \(consoleOutput)")
                //#if DEBUG
                //                rawMessages.append(consoleOutput)
                //#endif
                let clearOutput = consoleOutput.replacing(">....", with: "")
                var attributedString = ANSIConverter.convertAnsiToAttributedString(clearOutput)
#if canImport(UIKit)
                // The converter bakes a fixed-size font into every run, which overrides the console font size setting
                attributedString.uiKit.font = nil
#endif
                
                if pendingHistory != nil {
                    pendingHistory?.append(attributedString)
                    scheduleHistoryCommit(after: .milliseconds(300))
                } else {
                    messages.append(attributedString)
                }
                
            } else if let stats = message.serverStats {
                let cpu = doubleValue(stats["cpu_absolute"]) ?? 0
                let ram = doubleValue(stats["memory_bytes"]) ?? 0
                let disk = doubleValue(stats["disk_bytes"]) ?? 0
                let uptime = intValue(stats["uptime"]) ?? 0
                
                self.uptime = uptime
                
                let diskUsage = disk / pow(1024, 2)
                
                cpuUsage = cpu
                ramUsage = ram
                self.diskUsage = diskUsage
                
                appendUsageSamples(cpu: cpu, ram: ram, disk: diskUsage)
            } else if message.backupCompleted {
                await updateBackups?()
                
            } else if message.authSuccess {
                Logger().info("WebSocket authentication successful")
                
            } else if message.tokenExpiring {
                Logger().info("WebSocket token expiring soon")
                
                await connectConsole()
                
            } else if message.tokenExpired {
                await connectConsole()
            }
        } catch {
            networkCallError(#function, error)
        }
    }
}

private extension PanelVM {
    func scheduleHistoryCommit(after delay: Duration) {
        historyCommitTask?.cancel()
        
        historyCommitTask = Task { @MainActor [weak self] in
            try? await Task.sleep(for: delay)
            guard !Task.isCancelled else { return }
            
            self?.commitPendingHistory()
        }
    }
    
    func commitPendingHistory() {
        guard let pendingHistory else { return }
        
        self.pendingHistory = nil
        
        // Messages are swapped without animation, only the loading state change fades the console in
        messages = pendingHistory
        
        withAnimation(.smooth) {
            isConsoleLoading = false
        }
    }
    
    func discardPendingHistory() {
        historyCommitTask?.cancel()
        historyCommitTask = nil
        pendingHistory = nil
        
        withAnimation(.smooth) {
            isConsoleLoading = false
        }
    }
    
    func doubleValue(_ value: Any?) -> Double? {
        if let value = value as? Double {
            return value
        }
        
        if let value = value as? Int {
            return Double(value)
        }
        
        if let value = value as? NSNumber {
            return value.doubleValue
        }
        
        if let value = value as? String {
            return Double(value)
        }
        
        return nil
    }
    
    func intValue(_ value: Any?) -> Int? {
        if let value = value as? Int {
            return value
        }
        
        if let value = value as? Double {
            return Int(value)
        }
        
        if let value = value as? NSNumber {
            return value.intValue
        }
        
        if let value = value as? String,
           let number = Double(value) {
            return Int(number)
        }
        
        return nil
    }
    
    func appendUsageSamples(cpu: Double, ram: Double, disk: Double) {
        let sample = UsageSample(id: nextSampleId, timestamp: Date(), value: cpu)
        let ramSample = UsageSample(id: sample.id, timestamp: sample.timestamp, value: ram)
        let diskSample = UsageSample(id: sample.id, timestamp: sample.timestamp, value: disk)
        
        nextSampleId += 1
        
        cpuHistory.append(sample)
        ramHistory.append(ramSample)
        diskHistory.append(diskSample)
        
        trimHistoryIfNeeded()
    }
    
    func trimHistoryIfNeeded() {
        if cpuHistory.count > historyLimit {
            cpuHistory.removeFirst(cpuHistory.count - historyLimit)
        }
        
        if ramHistory.count > historyLimit {
            ramHistory.removeFirst(ramHistory.count - historyLimit)
        }
        
        if diskHistory.count > historyLimit {
            diskHistory.removeFirst(diskHistory.count - historyLimit)
        }
    }
}
