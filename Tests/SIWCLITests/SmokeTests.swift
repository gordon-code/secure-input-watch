import SIWCLI
import Testing

@Suite struct SIWCLISmokeTests {
    @Test func smoke() {
        var out = ""
        let code = CLI.run([], out: &out)
        #expect(code == 64)
        #expect(out.contains("usage:"))
    }
}
