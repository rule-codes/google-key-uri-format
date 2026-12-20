public import Google

extension Google.KeyUriFormat {
    @frozen public enum Digits: Hashable, Sendable, CaseIterable {
        case six
        case eight
    }
}

extension Google.KeyUriFormat.Digits {
    public var count: Int {
        switch self {
        case .six: 6
        case .eight: 8
        }
    }
}
