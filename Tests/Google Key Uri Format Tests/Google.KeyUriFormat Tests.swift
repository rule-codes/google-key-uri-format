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
        #expect(key.kind == .totp(period: .seconds(30)))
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
}
