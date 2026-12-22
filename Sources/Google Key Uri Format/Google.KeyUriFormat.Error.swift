public import Google

extension Google.KeyUriFormat {
    // UNFROZEN: new parse failures add cases
    public enum Error: Swift::Error, Equatable {
        case scheme
        case kind(String)
        case label
        case missingParameter(String)
        case invalidParameter(String)
    }
}

extension Google.KeyUriFormat.Error: Swift.Hashable {}
