public import Google

extension Google.KeyUriFormat {
    public struct Label: Hashable, Sendable {
        public let issuer: String?
        public let account: String

        public init(issuer: String? = nil, account: String) throws(Google.KeyUriFormat.Error) {
            guard !account.isEmpty, !account.contains(":"), !(issuer?.contains(":") ?? false) else { throw .label }
            self.issuer = issuer
            self.account = account
        }
    }
}
