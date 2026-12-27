public import Google

extension Google.KeyUriFormat {
    @frozen public enum Kind: Hashable {
        case totp(period: Period)
        case hotp(counter: UInt64)
    }
}
