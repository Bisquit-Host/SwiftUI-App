import SwiftUI

struct LocationChip: View {
    private let location: HostingLocation
    private let isSelected: Bool
    private let action: () -> Void

    private var isSoldOut: Bool {
        location.inStock == false
    }

    init(_ location: HostingLocation, isSelected: Bool, action: @escaping () -> Void) {
        self.location = location
        self.isSelected = isSelected
        self.action = action
    }
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                LocationChipIcon(location.flagUrl)
                    .saturation(isSoldOut ? 0 : 1)
                    .opacity(isSoldOut ? 0.6 : 1)

                VStack(alignment: .leading, spacing: 0) {
                    Text(location.name)
                        .subheadline(isSelected ? .semibold : .regular)
                        .foregroundStyle(isSelected ? .primary : .secondary)

                    if isSoldOut {
                        Text("Sold out")
                            .caption2()
                            .foregroundStyle(.tertiary)
                    }
                }
            }
            .padding(.vertical, 8)
            .padding(.horizontal, 14)
            .background(.fill.secondary.opacity(isSelected ? 1 : 0), in: .capsule)
            .overlay {
                Capsule()
                    .strokeBorder(.primary.opacity(isSelected ? 0 : 0.1), lineWidth: 1)
            }
            .contentShape(.capsule)
        }
        .buttonStyle(.plain)
    }
}
