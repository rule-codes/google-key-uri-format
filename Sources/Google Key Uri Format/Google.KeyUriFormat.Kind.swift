public import Google

extension Google.KeyUriFormat {
    @frozen public enum Kind: Hashable, Sendable {
        case totp(period: Duration)
        case hotp(counter: UInt64)
    }
}
