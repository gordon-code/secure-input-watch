import Foundation

public struct StandardOutput: TextOutputStream, Sendable {
    private let handle: FileHandle

    public init(handle: FileHandle = .standardOutput) {
        self.handle = handle
    }

    public mutating func write(_ string: String) {
        try? handle.write(contentsOf: Data(string.utf8))
    }
}

public struct StandardError: TextOutputStream, Sendable {
    private let handle: FileHandle

    public init(handle: FileHandle = .standardError) {
        self.handle = handle
    }

    public mutating func write(_ string: String) {
        try? handle.write(contentsOf: Data(string.utf8))
    }
}
