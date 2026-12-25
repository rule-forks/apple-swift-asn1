# swift-asn1

Building this package gives a work under the AGPL 3.0 (`LICENSE`) or under rule.codes' commercial licence, sold at https://rule.codes.

A fork of `apple/swift-asn1`. Not affiliated with `apple`.

The API of Apple's [swift-asn1](https://github.com/apple/swift-asn1) 1.8.1, over rule.codes' [iso-8824](https://github.com/rule-codes/iso-8824) (ASN.1), [iso-8825](https://github.com/rule-codes/iso-8825) (BER and DER) and [ietf-rfc-4648](https://github.com/rule-codes/ietf-rfc-4648) (Base64).

Code that is written against Apple's library builds against this one when its manifest changes the lines below. The module is still `SwiftASN1`, and Apple's own tests pass against it, unchanged.

| Apple's name | What gives it here |
|---|---|
| `DER.parse`, `BER.parse`, `ASN1Node`, `ASN1NodeCollection` | the parser and the node of iso-8825, which the types wrap |
| `DER.Serializer` | the serializer of iso-8825, which the struct wraps |
| `DER.sequence`, `explicitlyTagged`, `optionalExplicitlyTagged`, `lazySet` and the others that read a node | the functions of the same names of iso-8825. `DER.set` with a closure takes the fields in any order, as Apple's does and iso-8825's does not |
| `DERParseable`, `DERSerializable`, `BERParseable` and the other protocols | Apple's: their requirements throw any error, and those of iso-8825 throw a stated one |
| `ASN1Identifier`, `ASN1ObjectIdentifier`, `ASN1OctetString`, `ASN1Null`, the string types, `GeneralizedTime`, `UTCTime` | wrappers that hold the value of iso-8824. Where Apple takes more, so does the wrapper: `ASN1UTF8String` keeps bytes that are not UTF-8, and an object identifier takes and gives its first two components as Apple's does, so 2.100 reads as 4.20 |
| `ASN1BitString` | Apple's two properties, checked by iso-8824. In BER it refuses the constructed encoding, as Apple's does and iso-8825's does not |
| `ASN1IntegerRepresentable` and the numbers of the standard library | Apple's protocol; iso-8825 checks and writes the bytes. `IntegerBytesCollection` is Apple's code, since it also gives the byte that holds only the sign |
| `ASN1Error` | a wrapper over the error of iso-8824, with Apple's codes. The file and line it names are those of iso-8825, and some reasons are worded otherwise |
| `PEMDocument`, `PEMRepresentable` | Apple's code over the Base64 of ietf-rfc-4648. rule.codes' ietf-rfc-7468 refuses discriminators that Apple's takes |

```swift
// Apple's package
.package(url: "https://github.com/apple/swift-asn1", from: "1.8.1")
.product(name: "SwiftASN1", package: "swift-asn1")

// This fork
.package(url: "https://github.com/rule-forks/swift-asn1", branch: "main")
.product(name: "SwiftASN1", package: "swift-asn1")
```

On Apple platforms the manifest also declares at least version 27 for each platform it builds for, because this package does:

```swift
platforms: [.macOS("27.0"), .iOS("27.0")]
```

SwiftPM names a package by the last part of its URL, which is the same here as for Apple's, so only the `.package` line changes and each `package:` name stays. Where another dependency still takes `https://github.com/apple/swift-asn1`, as swift-crypto and swift-certificates do, the root package also sets a mirror, and SwiftPM fetches this fork in its place:

```sh
swift package config set-mirror --original https://github.com/apple/swift-asn1.git --mirror https://github.com/rule-forks/swift-asn1
```

A dependency that names a version of the upstream then takes this fork's `main` as well, because the root package names that branch. A scratch package on Linux with Swift 6.4.4 that also takes Apple's swift-certificates 1.23.1 proved these lines on 25 December 2026: with the mirror it builds. Without the mirror it built too, but SwiftPM warns that the two addresses are one package identity, which a later version makes an error.

On Apple platforms a mirror helps only where the package that takes the original declares version 27 too: SwiftPM refuses a package that depends on one with a higher minimum version than its own. Most libraries declare a lower one, and such a library needs a fork of its own before it can stand beside this one there. Linux has no such limit.

Name the branch `main`: there are no version tags until rule.codes' packages have theirs. It builds with Swift 6.4 for Linux and for macOS, iOS, tvOS, watchOS and visionOS 27, and it does not link Foundation.

The fork's own tests, in `Fork Tests`, cover what Apple's tests do not reach.

No rule.codes package depends on this one.

## What differs from swift-asn1

- input `a fraction of a second that is not digits`: a `GeneralizedTime` whose `rawFractionalSeconds` hold something else than digits, such as `1e-5`, is refused. Apple's keeps it and writes a time that it cannot read back itself. RFC 4517, section 3.3.13, gives the form of this ASN.1 type, and the fraction in it is one or more digits: `fraction = ( DOT / COMMA ) 1*(%x30-39)`.
- input `a fraction of a second below 0.0001`: a `GeneralizedTime` made from such `fractionalSeconds`, such as `1e-12`, is written with its digits. Apple's takes the digits from Swift's text of the number, which has an exponent there, and writes `.-12` for `1e-12`: not a time, by the same section of RFC 4517.
- input `an equals sign out of place in PEM`: a `PEMDocument` whose Base64 has a `=` in the wrong place or one too many, such as `AQ=A`, `====` or `AQID=`, is refused. Apple's reads it on Linux as if it were good. RFC 7468, section 2, asks for Base64 as RFC 4648, section 4, defines it, and there `=` stands only at the end, and only to fill the last four characters.

## License

This package's own code is under AGPL 3.0 only, in `LICENSE`. rule.codes sells a commercial licence for it at https://rule.codes. The names, tests, documentation pages and the code marked above as Apple's are Apple's and the SwiftASN1 project authors', under the Apache 2.0 licence in `LICENSE-APACHE`, with their notice in `NOTICE` and their contributors in `CONTRIBUTORS.txt`. Each file that comes from the upstream keeps its header, and a changed one says so.
