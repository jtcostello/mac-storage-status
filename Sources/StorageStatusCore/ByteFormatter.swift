import Foundation

public enum StorageByteFormatter {
    private static let megabyte = 1_000_000.0
    private static let gigabyte = 1_000_000_000.0
    private static let terabyte = 1_000_000_000_000.0

    public static func string(forBytes bytes: Int64) -> String {
        storageString(forBytes: bytes)
    }

    public static func signedString(forByteDelta bytes: Int64) -> String {
        let prefix = bytes > 0 ? "+" : "-"
        return "\(prefix)\(storageString(forBytes: abs(bytes)))"
    }

    private static func storageString(forBytes bytes: Int64) -> String {
        let clampedBytes = max(0, bytes)
        let value = Double(clampedBytes)

        if value >= terabyte {
            return formatted(value / terabyte, unit: "TB")
        }

        if value >= gigabyte {
            return formatted(value / gigabyte, unit: "GB")
        }

        return formatted(value / megabyte, unit: "MB")
    }

    private static func formatted(_ value: Double, unit: String) -> String {
        let roundedValue = (value * 10).rounded() / 10

        let text: String
        if roundedValue.rounded() == roundedValue {
            text = String(Int(roundedValue))
        } else {
            text = String(format: "%.1f", roundedValue)
        }

        return "\(text) \(unit)"
    }
}
