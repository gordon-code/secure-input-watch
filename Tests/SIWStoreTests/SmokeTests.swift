import SIWStore
import Testing

@Suite struct SIWStoreSmokeTests {
    @Test func smoke() {
        #expect(SIWStoreInfo.version == "0.1.0")
    }
}
