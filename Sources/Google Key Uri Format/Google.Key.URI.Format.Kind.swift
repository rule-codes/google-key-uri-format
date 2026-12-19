public import Google

extension Google.Key.URI.Format {
    @frozen public enum Kind: Hashable, Sendable {
        case totp(period: Duration)
        case hotp(counter: UInt64)
    }
}
