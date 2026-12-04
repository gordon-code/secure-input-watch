import SIWPlatform
import Testing

@Suite struct SIWPlatformSmokeTests {
    @Test func smoke() {
        #expect(SIWPlatformInfo.version == "0.1.0")
    }
}
