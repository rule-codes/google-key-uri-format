internal import ASCII
public import Byte
public import Google
internal import IETF_RFC_3986
internal import IETF_RFC_4648

extension Google.Key.URI.Format {
    public struct Key: Hashable, Sendable {
        public let kind: Kind
        public let label: Label
        public let secret: [Byte]
        public let issuer: String?
        public let algorithm: Algorithm
        public let digits: Digits

        public init(
            kind: Kind,
            label: Label,
            secret: [Byte],
            issuer: String? = nil,
            algorithm: Algorithm = .sha1,
            digits: Digits = .six
        ) {
            self.kind = kind
            self.label = label
            self.secret = secret
            self.issuer = issuer
            self.algorithm = algorithm
            self.digits = digits
        }
    }
}

extension Google.Key.URI.Format.Key {
    public static let period: Duration = .seconds(30)

    public var text: String {
        var parameters = ["secret=" + Self.base32(secret)]
        if let issuer { parameters.append("issuer=" + Self.encoded(issuer)) }
        parameters.append("algorithm=" + algorithm.rawValue)
        parameters.append("digits=\(digits.count)")
        let type: String
        switch kind {
        case .totp(let period):
            type = "totp"
            parameters.append("period=\(period.components.seconds)")

        case .hotp(let counter):
            type = "hotp"
            parameters.append("counter=\(counter)")
        }
        let label = (label.issuer.map { Self.encoded($0) + ":" } ?? "") + Self.encoded(label.account)
        return "otpauth://\(type)/\(label)?" + parameters.joined(separator: "&")
    }

    public init(_ text: some StringProtocol) throws(Google.Key.URI.Format.Error) {
        let text = String(text)
        guard text.hasPrefix("otpauth://") else { throw .scheme }
        let rest = text.dropFirst("otpauth://".count)
        guard let slash = rest.firstIndex(of: "/") else { throw .label }
        let type = String(rest[..<slash])
        let afterType = rest[rest.index(after: slash)...]
        let query = afterType.firstIndex(of: "?")
        let rawLabel = Self.decoded(afterType[..<(query ?? afterType.endIndex)])
        var parameters: [String: String] = [:]
        if let query {
            for pair in afterType[afterType.index(after: query)...].split(separator: "&") {
                let parts = pair.split(separator: "=", maxSplits: 1)
                parameters[String(parts[0])] = parts.count == 2 ? Self.decoded(parts[1]) : ""
            }
        }
        let label: Google.Key.URI.Format.Label
        if let colon = rawLabel.firstIndex(of: ":") {
            let account = rawLabel[rawLabel.index(after: colon)...].drop { $0 == " " }
            label = try Google.Key.URI.Format.Label(issuer: String(rawLabel[..<colon]), account: String(account))
        } else {
            label = try Google.Key.URI.Format.Label(account: rawLabel)
        }
        guard let encodedSecret = parameters["secret"] else { throw .missingParameter("secret") }
        guard let secret = IETF.RFC.`4648`.Base32.decode(encodedSecret.uppercased(), strictness: .lenient) else {
            throw .invalidParameter("secret")
        }
        let kind: Google.Key.URI.Format.Kind
        switch type {
        case "totp":
            var period = Self.period
            if let text = parameters["period"] {
                guard let seconds = Int64(text), seconds > 0 else { throw .invalidParameter("period") }
                period = .seconds(seconds)
            }
            kind = .totp(period: period)

        case "hotp":
            guard let text = parameters["counter"] else { throw .missingParameter("counter") }
            guard let counter = UInt64(text) else { throw .invalidParameter("counter") }
            kind = .hotp(counter: counter)

        default:
            throw .kind(type)
        }
        var algorithm = Google.Key.URI.Format.Algorithm.sha1
        if let text = parameters["algorithm"] {
            guard let value = Google.Key.URI.Format.Algorithm(rawValue: text) else { throw .invalidParameter("algorithm") }
            algorithm = value
        }
        var digits = Google.Key.URI.Format.Digits.six
        if let text = parameters["digits"] {
            switch text {
            case "6": digits = .six
            case "8": digits = .eight
            default: throw .invalidParameter("digits")
            }
        }
        self.init(kind: kind, label: label, secret: secret, issuer: parameters["issuer"], algorithm: algorithm, digits: digits)
    }

    static func base32(_ bytes: [Byte]) -> String {
        String(decoding: IETF.RFC.`4648`.Base32.encode(bytes, padding: .omitted).map(\.underlying), as: UTF8.self)
    }

    static func encoded(_ text: String) -> String {
        String(decoding: IETF.RFC.`3986`.percentEncode(Swift.Array(text.utf8)), as: UTF8.self)
    }

    static func decoded(_ text: some StringProtocol) -> String {
        String(decoding: IETF.RFC.`3986`.percentDecode(Swift.Array(text.utf8)), as: UTF8.self)
    }
}
