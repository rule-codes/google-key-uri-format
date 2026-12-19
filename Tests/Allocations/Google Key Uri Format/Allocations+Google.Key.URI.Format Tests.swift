#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Byte
    import Google
    import Google_Key_Uri_Format
    import Testing

    extension Allocations {
        // WHY: never mutated after init; the count reads it so the call is not folded at compile time.
        nonisolated(unsafe) static let keyText = "otpauth://totp/Example:alice@google.com?secret=JBSWY3DPEHPK3PXP&issuer=Example"
        // WHY: never mutated after init; the count reads it so the call is not folded at compile time.
        nonisolated(unsafe) static let keySecret: [Byte] = Array(1...10).map { Byte(bitPattern: $0) }

        @Test
        func `Key init by hand`() throws {
            let label = try Google.Key.URI.Format.Label(issuer: "Example", account: "alice")
            Self.record("Google.Key.URI.Format.Key.init(kind:label:secret:issuer:algorithm:digits:)", expected: 0) {
                Benchmark.consume(
                    Google.Key.URI.Format.Key(kind: .totp(period: .seconds(30)), label: label, secret: Self.keySecret)
                )
            }
        }

        @Test
        func `Key text by hand`() throws {
            let key = Google.Key.URI.Format.Key(
                kind: .totp(period: .seconds(30)),
                label: try .init(issuer: "Example", account: "alice"),
                secret: Self.keySecret
            )
            // CEILING: The text is built from percent-encoded and Base32 strings joined together; each piece is one heap string.
            Self.record("Google.Key.URI.Format.Key.text", expected: 16) {
                Benchmark.consume(key.text)
            }
        }

        @Test
        func `Key parse by hand`() {
            // CEILING: The parse splits the text into strings and decodes the secret; each piece is one heap value.
            Self.record("Google.Key.URI.Format.Key.init(_:)", expected: 19) {
                do { Benchmark.consume(try Google.Key.URI.Format.Key(Self.keyText)) } catch { Benchmark.consume(0) }
            }
        }
    }
#endif
