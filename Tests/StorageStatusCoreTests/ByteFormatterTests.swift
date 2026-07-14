import Testing

@testable import StorageStatusCore

struct ByteFormatterTests {
    @Test func formatsGigabytesWithoutDecimalsForWholeNumbers() {
        #expect(StorageByteFormatter.string(forBytes: 287_000_000_000) == "287 GB")
    }

    @Test func keepsFractionalGigabytesVisibleAboveOneHundredGigabytes() {
        #expect(StorageByteFormatter.string(forBytes: 287_500_000_000) == "287.5 GB")
    }

    @Test func formatsTerabytesWithOneDecimalWhenHelpful() {
        #expect(StorageByteFormatter.string(forBytes: 1_500_000_000_000) == "1.5 TB")
    }

    @Test func clampsNegativeValuesToZero() {
        #expect(StorageByteFormatter.string(forBytes: -1) == "0 MB")
    }

    @Test func formatsSignedDeltas() {
        #expect(StorageByteFormatter.signedString(forByteDelta: 2_000_000_000) == "+2 GB")
        #expect(StorageByteFormatter.signedString(forByteDelta: -1_500_000_000) == "-1.5 GB")
    }
}
