# google-key-uri-format

Not affiliated with or endorsed by Google.

Google's Key Uri Format for one-time password secrets (otpauth).

Class: standard.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €2,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/google-key-uri-format", branch: "main")`
- `.product(name: "Google Key Uri Format", package: "google-key-uri-format")`

Module `Either` here has the same name as the one of pointfreeco/swift-prelude; to use both, write:

`.product(name: "Either", package: "swift-prelude", moduleAliases: ["Either": "PointFreeEither"])`

Module `Tagged` here has the same name as the one of pointfreeco/swift-tagged; to use both, write:

`.product(name: "Tagged", package: "swift-tagged", moduleAliases: ["Tagged": "PointFreeTagged"])`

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
- `Google.KeyUriFormat.Period` (struct)
