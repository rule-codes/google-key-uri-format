public import Google

extension Google.Key.URI.Format {
    @frozen public enum Digits: Hashable, Sendable, CaseIterable {
        case six
        case eight
    }
}

extension Google.Key.URI.Format.Digits {
    public var count: Int {
        switch self {
        case .six: 6
        case .eight: 8
        }
    }
}
