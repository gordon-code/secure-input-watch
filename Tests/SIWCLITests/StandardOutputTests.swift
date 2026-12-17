import Foundation
import SIWCLI
import Testing

@Suite struct StandardOutputTests {
    @Test func standardOutputWritesToInjectedHandle() throws {
        let pipe = Pipe()
        var out = StandardOutput(handle: pipe.fileHandleForWriting)
        out.write("hello ")
        out.write("")
        out.write("world\n")
        try pipe.fileHandleForWriting.close()

        let data = try pipe.fileHandleForReading.readToEnd() ?? Data()
        #expect(String(decoding: data, as: UTF8.self) == "hello world\n")
    }

    @Test func standardOutputWorksWithCLIRun() throws {
        let pipe = Pipe()
        var out = StandardOutput(handle: pipe.fileHandleForWriting)
        let code = CLI.run([], out: &out)
        try pipe.fileHandleForWriting.close()

        let data = try pipe.fileHandleForReading.readToEnd() ?? Data()
        #expect(code == 64)
        #expect(String(decoding: data, as: UTF8.self).contains("usage:"))
    }

    @Test func standardErrorWritesToInjectedHandle() throws {
        let pipe = Pipe()
        var err = StandardError(handle: pipe.fileHandleForWriting)
        err.write("error: ")
        err.write("failed\n")
        try pipe.fileHandleForWriting.close()

        let data = try pipe.fileHandleForReading.readToEnd() ?? Data()
        #expect(String(decoding: data, as: UTF8.self) == "error: failed\n")
    }

    @Test func writingToClosedHandleDoesNotCrash() throws {
        let outPipe = Pipe()
        try outPipe.fileHandleForWriting.close()
        var out = StandardOutput(handle: outPipe.fileHandleForWriting)
        out.write("ignored\n")

        let errPipe = Pipe()
        try errPipe.fileHandleForWriting.close()
        var err = StandardError(handle: errPipe.fileHandleForWriting)
        err.write("ignored\n")

        #expect((try outPipe.fileHandleForReading.readToEnd() ?? Data()).isEmpty)
        #expect((try errPipe.fileHandleForReading.readToEnd() ?? Data()).isEmpty)
    }
}
