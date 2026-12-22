public import Google

extension Google.KeyUriFormat {
    @frozen public enum Algorithm: String, Hashable, CaseIterable {
        case sha1 = "SHA1"
        case sha256 = "SHA256"
        case sha512 = "SHA512"
    }
}
