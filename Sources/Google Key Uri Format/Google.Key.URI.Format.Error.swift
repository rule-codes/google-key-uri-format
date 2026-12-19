public import Google

extension Google.Key.URI.Format {
    // UNFROZEN: new parse failures add cases
    public enum Error: Swift::Error, Sendable, Equatable {
        case scheme
        case kind(String)
        case label
        case missingParameter(String)
        case invalidParameter(String)
    }
}
