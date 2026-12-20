import Foundation
import SIWCLI
import Testing
import os

private final class BundleToken {}

@Suite struct SIWCLISmokeTests {
    @Test func smoke() {
        var out = ""
        let code = CLI.run([], out: &out)
        #expect(code == 64)
        #expect(out.contains("usage:"))
    }

    @Test func executableUsageSmoke() throws {
        let productsDir = Bundle(for: BundleToken.self).bundleURL.deletingLastPathComponent()
        let executableURL = productsDir.appendingPathComponent("secure-input-watch")
        try #require(FileManager.default.isExecutableFile(atPath: executableURL.path))

        let stdoutPipe = Pipe()
        let stderrPipe = Pipe()
        let process = Process()
        process.executableURL = executableURL
        process.arguments = []
        process.standardOutput = stdoutPipe
        process.standardError = stderrPipe

        try process.run()
        let group = DispatchGroup()
        defer { group.wait() }
        defer {
            if process.isRunning {
                process.terminate()
            }
            process.waitUntilExit()
        }

        let stderrHandle = stderrPipe.fileHandleForReading
        let stderrResult = OSAllocatedUnfairLock<Result<Data, Error>?>(initialState: nil)
        DispatchQueue.global(qos: .userInitiated).async(group: group) {
            let result = Result { try stderrHandle.readToEnd() ?? Data() }
            stderrResult.withLock { $0 = result }
        }

        let stdoutBytes = try stdoutPipe.fileHandleForReading.readToEnd() ?? Data()
        group.wait()
        let stderrBytes = try #require(stderrResult.withLock { $0 }).get()
        process.waitUntilExit()

        let stdout = String(decoding: stdoutBytes, as: UTF8.self)
        let stderr = String(decoding: stderrBytes, as: UTF8.self)
        #expect(process.terminationStatus == 64)
        #expect(stdout.contains("usage:"))
        #expect(stderr.isEmpty)
    }
}
