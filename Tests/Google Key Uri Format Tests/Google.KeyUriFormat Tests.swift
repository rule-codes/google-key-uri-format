import Google_Key_Uri_Format
import Testing

@Suite
struct `Google.KeyUriFormat Tests` {
    static let hello: [Byte] = Array("Hello!".utf8).map(Byte.init(bitPattern:)) + [0xDE, 0xAD, 0xBE, 0xEF].map(Byte.init(bitPattern:))
}

extension `Google.KeyUriFormat Tests` {
    @Test
    func `the first example reads`() throws {
        let key = try Google.KeyUriFormat.Key("otpauth://totp/Example:alice@google.com?secret=JBSWY3DPEHPK3PXP&issuer=Example")
        #expect(key.kind == .totp(period: .init()))
        #expect(key.label.issuer == "Example")
        #expect(key.label.account == "alice@google.com")
        #expect(key.secret == Self.hello)
        #expect(key.issuer == "Example")
        #expect(key.algorithm == .sha1)
        #expect(key.digits == .six)
    }

    @Test
    func `the example with every parameter reads`() throws {
        let key = try Google.KeyUriFormat.Key(
            "otpauth://totp/ACME%20Co:john.doe@email.com?secret=HXDMVJECJJWSRB3HWIZR4IFUGFTMXBOZ&issuer=ACME%20Co&algorithm=SHA1&digits=6&period=30"
        )
        #expect(key.label.issuer == "ACME Co")
        #expect(key.issuer == "ACME Co")
        #expect(key.secret.count == 20)
    }

    @Test
    func `a key reads back from its text`() throws {
        let key = Google.KeyUriFormat.Key(
            kind: .hotp(counter: 7),
            label: try Google.KeyUriFormat.Label(issuer: "Big Corporation", account: "alice@bigco.com"),
            secret: Self.hello,
            issuer: "Big Corporation",
            algorithm: .sha256,
            digits: .eight
        )
        #expect(try Google.KeyUriFormat.Key(key.text) == key)
    }

    @Test
    func `a label without an issuer is the account alone`() throws {
        let text = "otpauth://totp/alice?secret=JBSWY3DPEHPK3PXP&algorithm=SHA1&digits=6&period=30"
        #expect(try Google.KeyUriFormat.Key(text).text == text)
    }

    @Test
    func `hotp needs a counter and the type is totp or hotp`() {
        #expect(throws: Google.KeyUriFormat.Error.missingParameter("counter")) {
            try Google.KeyUriFormat.Key("otpauth://hotp/a?secret=JBSWY3DPEHPK3PXP")
        }
        #expect(throws: Google.KeyUriFormat.Error.kind("motp")) {
            try Google.KeyUriFormat.Key("otpauth://motp/a?secret=JBSWY3DPEHPK3PXP")
        }
        #expect(throws: Google.KeyUriFormat.Error.missingParameter("secret")) {
            try Google.KeyUriFormat.Key("otpauth://totp/a")
        }
    }

    @Test
    func `digits are 6 or 8 and neither part of the label holds a colon`() {
        #expect(throws: Google.KeyUriFormat.Error.invalidParameter("digits")) {
            try Google.KeyUriFormat.Key("otpauth://totp/a?secret=JBSWY3DPEHPK3PXP&digits=7")
        }
        #expect(throws: Google.KeyUriFormat.Error.label) {
            try Google.KeyUriFormat.Label(issuer: "a:b", account: "c")
        }
    }

    @Test
    func `a key writes every parameter it holds`() throws {
        let label = try Google.KeyUriFormat.Label(issuer: "ACME Co", account: "john@email.com")
        let totp = Google.KeyUriFormat.Key(
            kind: .totp(period: try .init(seconds: 60)),
            label: label,
            secret: Self.hello,
            issuer: "ACME Co",
            algorithm: .sha512,
            digits: .eight
        )
        #expect(
            totp.text
                == "otpauth://totp/ACME%20Co:john%40email.com?secret=JBSWY3DPEHPK3PXP&issuer=ACME%20Co&algorithm=SHA512&digits=8&period=60"
        )
        let hotp = Google.KeyUriFormat.Key(kind: .hotp(counter: .max), label: label, secret: [])
        #expect(
            hotp.text == "otpauth://hotp/ACME%20Co:john%40email.com?secret=&algorithm=SHA1&digits=6&counter=18446744073709551615"
        )
        #expect(try Google.KeyUriFormat.Key(totp.text) == totp)
        #expect(try Google.KeyUriFormat.Key(hotp.text) == hotp)
    }

    @Test
    func `a period is a positive number of whole seconds`() throws {
        #expect(Google.KeyUriFormat.Key.period.duration == .seconds(30))
        #expect(try Google.KeyUriFormat.Period(seconds: 1).duration == .seconds(1))
        #expect(try Google.KeyUriFormat.Period(seconds: .max).duration == .seconds(Int64.max))
        for seconds in [0, -1, .min] as [Int64] {
            #expect(throws: Google.KeyUriFormat.Error.invalidParameter("period")) {
                try Google.KeyUriFormat.Period(seconds: seconds)
            }
        }
        let longest = "otpauth://totp/a?secret=JBSWY3DPEHPK3PXP&algorithm=SHA1&digits=6&period=9223372036854775807"
        #expect(try Google.KeyUriFormat.Key(longest).text == longest)
    }

    @Test(
        arguments: [
            ("https://totp/a?secret=JBSWY3DPEHPK3PXP", .scheme),
            ("otpauth://totp", .label),
            ("otpauth://totp/?secret=JBSWY3DPEHPK3PXP", .label),
            ("otpauth://totp/a:b:c?secret=JBSWY3DPEHPK3PXP", .label),
            ("otpauth://totp/a?secret=1", .invalidParameter("secret")),
            ("otpauth://totp/a?secret=JBSWY3DPEHPK3PXP&period=0", .invalidParameter("period")),
            ("otpauth://totp/a?secret=JBSWY3DPEHPK3PXP&period=x", .invalidParameter("period")),
            ("otpauth://hotp/a?secret=JBSWY3DPEHPK3PXP&counter=-1", .invalidParameter("counter")),
            ("otpauth://totp/a?secret=JBSWY3DPEHPK3PXP&algorithm=MD5", .invalidParameter("algorithm")),
        ] as [(String, Google.KeyUriFormat.Error)]
    )
    func `a text that breaks the format says where`(text: String, error: Google.KeyUriFormat.Error) {
        #expect(throws: error) { try Google.KeyUriFormat.Key(text) }
    }

    @Test
    func `a parameter without a name or a value is read as empty`() throws {
        let key = try Google.KeyUriFormat.Key("otpauth://totp/a?=&=x&&issuer&secret=JBSWY3DPEHPK3PXP")
        #expect(key.issuer?.isEmpty == true)
        #expect(key.secret == Self.hello)
        #expect(throws: Google.KeyUriFormat.Error.missingParameter("secret")) {
            try Google.KeyUriFormat.Key("otpauth://totp/a?=")
        }
    }

    @Test
    func `spaces between the issuer and the account are no part of the label`() throws {
        let key = try Google.KeyUriFormat.Key("otpauth://totp/Example%3A%20%20alice%20b?secret=JBSWY3DPEHPK3PXP")
        #expect(key.label == (try Google.KeyUriFormat.Label(issuer: "Example", account: "alice b")))
        #expect(throws: Google.KeyUriFormat.Error.label) { try Google.KeyUriFormat.Label(account: "") }
        #expect(throws: Google.KeyUriFormat.Error.label) { try Google.KeyUriFormat.Label(account: "a:b") }
    }
}
