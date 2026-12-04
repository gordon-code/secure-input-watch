import Testing
import SIWCore

@Suite struct SIWCoreSmokeTests {
    @Test func smoke() {
        #expect(SIWCoreInfo.version == "0.1.0")
    }
}
