public import Google

extension Google.KeyUriFormat {
    @frozen public struct Period: Hashable {
        public let seconds: Int64

        public init() {
            self.seconds = 30
        }

        public init(seconds: Int64) throws(Google.KeyUriFormat.Error) {
            guard seconds > 0 else { throw .invalidParameter("period") }
            self.seconds = seconds
        }
    }
}

extension Google.KeyUriFormat.Period {
    public var duration: Duration { .seconds(seconds) }
}
