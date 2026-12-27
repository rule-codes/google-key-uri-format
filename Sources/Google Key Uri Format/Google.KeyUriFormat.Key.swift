internal import ASCII
public import Byte
public import Google
internal import IETF_RFC_3986
internal import IETF_RFC_4648
internal import Product_Macro

extension Google.KeyUriFormat {
    @Memberwise
    public struct Key: Hashable, Sendable {
        public let kind: Kind
        public let label: Label
        public let secret: [Byte]
        @Default(nil) public let issuer: String?
        @Default(Algorithm.sha1) public let algorithm: Algorithm
        @Default(Digits.six) public let digits: Digits
    }
}

extension Google.KeyUriFormat.Key {
    public static let period = Google.KeyUriFormat.Period()

    public var text: String {
        var parameters = ["secret=" + Self.base32(secret)]
        if let issuer { parameters.append("issuer=" + Self.encoded(issuer)) }
        parameters.append("algorithm=" + algorithm.rawValue)
        parameters.append("digits=\(digits.count)")
        let type: String
        switch kind {
        case .totp(let period):
            type = "totp"
            parameters.append("period=\(period.seconds)")

        case .hotp(let counter):
            type = "hotp"
            parameters.append("counter=\(counter)")
        }
        let label = (label.issuer.map { Self.encoded($0) + ":" } ?? "") + Self.encoded(label.account)
        return "otpauth://\(type)/\(label)?" + parameters.joined(separator: "&")
    }

    public init(_ text: some StringProtocol) throws(Google.KeyUriFormat.Error) {
        let text = String(text)
        guard text.hasPrefix("otpauth://") else { throw .scheme }
        let rest = text.dropFirst("otpauth://".count)
        let path = rest.drop { $0 != "/" }
        guard !path.isEmpty else { throw .label }
        let type = String(rest.prefix { $0 != "/" })
        let rawLabel = Self.decoded(path.dropFirst().prefix { $0 != "?" })
        var parameters: [String: String] = [:]
        for pair in path.drop(while: { $0 != "?" }).dropFirst().split(separator: "&") {
            parameters[String(pair.prefix { $0 != "=" })] = Self.decoded(pair.drop { $0 != "=" }.dropFirst())
        }
        let label: Google.KeyUriFormat.Label
        if rawLabel.contains(":") {
            let account = rawLabel.drop { $0 != ":" }.dropFirst().drop { $0 == " " }
            label = try Google.KeyUriFormat.Label(issuer: String(rawLabel.prefix { $0 != ":" }), account: String(account))
        } else {
            label = try Google.KeyUriFormat.Label(account: rawLabel)
        }
        guard let encodedSecret = parameters["secret"] else { throw .missingParameter("secret") }
        guard let secret = IETF.RFC.`4648`.Base32.decode(encodedSecret.uppercased(), strictness: .lenient) else {
            throw .invalidParameter("secret")
        }
        let kind: Google.KeyUriFormat.Kind
        switch type {
        case "totp":
            var period = Self.period
            if let text = parameters["period"] {
                guard let seconds = Int64(text) else { throw .invalidParameter("period") }
                period = try Google.KeyUriFormat.Period(seconds: seconds)
            }
            kind = .totp(period: period)

        case "hotp":
            guard let text = parameters["counter"] else { throw .missingParameter("counter") }
            guard let counter = UInt64(text) else { throw .invalidParameter("counter") }
            kind = .hotp(counter: counter)

        default:
            throw .kind(type)
        }
        var algorithm = Google.KeyUriFormat.Algorithm.sha1
        if let text = parameters["algorithm"] {
            guard let value = Google.KeyUriFormat.Algorithm(rawValue: text) else { throw .invalidParameter("algorithm") }
            algorithm = value
        }
        var digits = Google.KeyUriFormat.Digits.six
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
        String(decoding: IETF.RFC.`3986`.percentEncode(text.utf8), as: UTF8.self)
    }

    static func decoded(_ text: some StringProtocol) -> String {
        String(decoding: IETF.RFC.`3986`.percentDecode(text.utf8), as: UTF8.self)
    }
}
