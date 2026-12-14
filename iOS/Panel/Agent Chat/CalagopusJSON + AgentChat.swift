import Calagopus

extension CalagopusJSON {
    var objectValue: [String: CalagopusJSON]? {
        if case .object(let value) = self {
            return value
        }
        
        return nil
    }
    
    var arrayValue: [CalagopusJSON]? {
        if case .array(let value) = self {
            return value
        }
        
        return nil
    }
    
    var stringValue: String? {
        if case .string(let value) = self {
            return value
        }
        
        return nil
    }
    
    var boolValue: Bool? {
        if case .bool(let value) = self {
            return value
        }
        
        return nil
    }
    
    var intValue: Int? {
        switch self {
        case .number(let value): Int(value)
        case .string(let value): Int(value)
        default: nil
        }
    }
    
    var doubleValue: Double? {
        switch self {
        case .number(let value): value
        case .string(let value): Double(value)
        default: nil
        }
    }
    
    /// A compact single-line rendering for tool arguments
    var displayText: String {
        switch self {
        case .null: "null"
        case .bool(let value): value ? "true" : "false"
        case .number(let value): value.rounded() == value ? String(Int(value)) : String(value)
        case .string(let value): value
        case .array(let values): values.map(\.displayText).joined(separator: ", ")
        case .object(let values): values
            .sorted { $0.key < $1.key }
            .map { "\($0.key): \($0.value.displayText)" }
            .joined(separator: ", ")
        }
    }
}
