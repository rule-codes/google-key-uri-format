# google-key-uri-format

Google's Key Uri Format for one-time password secrets (otpauth).

Class: standard.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €1,000 a year.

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

- `Google.KeyUriFormat` (enum)
- `Google.KeyUriFormat.Algorithm` (enum)
- `Google.KeyUriFormat.Digits` (enum)
- `Google.KeyUriFormat.Error` (enum)
- `Google.KeyUriFormat.Key` (struct)
- `Google.KeyUriFormat.Kind` (enum)
- `Google.KeyUriFormat.Label` (struct)

## Laws

- A key is `otpauth://TYPE/LABEL?PARAMETERS`, with TYPE `totp` or `hotp` (Google's wiki page "Key Uri Format").
- The label is an account name, optionally after an issuer and a colon; neither part holds a colon.
- `secret` is required, Base32 without padding. `counter` is required for `hotp`.
- `algorithm` defaults to SHA1, `digits` to 6 (6 or 8), and a TOTP `period` to 30 seconds.
