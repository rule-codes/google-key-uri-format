# google-key-uri-format

Use this package when a server provisions a one-time password key for an authenticator app as an otpauth URI, the Key Uri Format Google documents for Google Authenticator, or reads one back.

Class: standard.

## Install

- `.package(url: "https://github.com/rule-codes/google-key-uri-format", branch: "main")`
- `.product(name: "Google Key Uri Format", package: "google-key-uri-format")`

## Products

- `Google Key Uri Format` (library)

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### Google_Key_Uri_Format

- `Google.Key.URI.Format` (enum)
- `Google.Key.URI.Format.Algorithm` (enum)
- `Google.Key.URI.Format.Digits` (enum)
- `Google.Key.URI.Format.Error` (enum)
- `Google.Key.URI.Format.Key` (struct)
- `Google.Key.URI.Format.Kind` (enum)
- `Google.Key.URI.Format.Label` (struct)

## Laws

- A key is `otpauth://TYPE/LABEL?PARAMETERS`, with TYPE `totp` or `hotp` (Google's wiki page "Key Uri Format").
- The label is an account name, optionally after an issuer and a colon; neither part holds a colon.
- `secret` is required, Base32 without padding. `counter` is required for `hotp`.
- `algorithm` defaults to SHA1, `digits` to 6 (6 or 8), and a TOTP `period` to 30 seconds.
