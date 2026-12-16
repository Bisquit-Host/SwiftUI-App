import SwiftUI
import Calagopus

struct ServerPreviewLimits: View {
    let limits: CalagopusServerLimits
    
    var body: some View {
        HStack {
            ServerPreviewLimitTile("CPU", systemImage: "cpu", value: limits.cpu > 0 ? "\(limits.cpu)%" : nil)
            
            ServerPreviewLimitTile("RAM", systemImage: "memorychip", value: formatMebibytes(limits.memory))
            
            ServerPreviewLimitTile("Disk", systemImage: "internaldrive", value: formatMebibytes(limits.disk))
        }
    }
    
    private func formatMebibytes(_ value: Int64) -> String? {
        guard value > 0 else {
            return nil
        }
        
        return (value * 1024 * 1024).formatted(.byteCount(style: .memory))
    }
}
