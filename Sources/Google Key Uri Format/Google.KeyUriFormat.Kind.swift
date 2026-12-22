public import Google

extension Google.KeyUriFormat {
    @frozen public enum Kind: Hashable {
        case totp(period: Duration)
        case hotp(counter: UInt64)
    }
}
