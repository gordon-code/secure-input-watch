import Foundation

public struct StandardOutput: TextOutputStream, Sendable {
    public init() {}

    public mutating func write(_ string: String) {
        try? FileHandle.standardOutput.write(contentsOf: Data(string.utf8))
    }
}

public struct StandardError: TextOutputStream, Sendable {
    public init() {}

    public mutating func write(_ string: String) {
        try? FileHandle.standardError.write(contentsOf: Data(string.utf8))
    }
}
