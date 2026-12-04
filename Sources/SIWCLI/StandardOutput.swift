import Foundation

public struct StandardOutput: TextOutputStream {
    public init() {}

    public mutating func write(_ string: String) {
        if let data = string.data(using: .utf8) {
            FileHandle.standardOutput.write(data)
        }
    }
}

public struct StandardError: TextOutputStream {
    public init() {}

    public mutating func write(_ string: String) {
        if let data = string.data(using: .utf8) {
            FileHandle.standardError.write(data)
        }
    }
}
