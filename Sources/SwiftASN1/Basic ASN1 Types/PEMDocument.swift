// ===----------------------------------------------------------------------===//
//
// This source file is part of the SwiftASN1 open source project
//
// Copyright (c) 2019-2020 Apple Inc. and the SwiftASN1 project authors
// Licensed under Apache License v2.0
//
// See LICENSE.txt for license information
// See CONTRIBUTORS.txt for the list of SwiftASN1 project authors
//
// SPDX-License-Identifier: Apache-2.0
//
// ===----------------------------------------------------------------------===//

// Changed by rule-forks from the original. The changes are in the history of this repository.

import Byte
import IETF_RFC_4648

public protocol PEMSerializable: DERSerializable {
    static var defaultPEMDiscriminator: String { get }

    func serializeAsPEM(discriminator: String) throws -> PEMDocument
}

public protocol PEMParseable: DERParseable {
    static var defaultPEMDiscriminator: String { get }

    init(pemDocument: PEMDocument) throws
}

public typealias PEMRepresentable = PEMSerializable & PEMParseable

extension PEMParseable {

    public init(pemEncoded pemString: String) throws {
        try self.init(pemDocument: try PEMDocument(pemString: pemString))
    }

    public init(pemDocument: PEMDocument) throws {
        guard pemDocument.discriminator == Self.defaultPEMDiscriminator else {
            throw ASN1Error.invalidPEMDocument(
                reason:
                    "PEMDocument has incorrect discriminator \(pemDocument.discriminator). Expected \(Self.defaultPEMDiscriminator) instead"
            )
        }

        try self.init(derEncoded: pemDocument.derBytes)
    }
}

extension PEMSerializable {
    public func serializeAsPEM(discriminator: String) throws -> PEMDocument {
        var serializer = DER.Serializer()
        try serializer.serialize(self)

        return PEMDocument(type: discriminator, derBytes: serializer.serializedBytes)
    }

    public func serializeAsPEM() throws -> PEMDocument {
        try self.serializeAsPEM(discriminator: Self.defaultPEMDiscriminator)
    }
}

public struct PEMDocument: Hashable, Sendable {

    public var discriminator: String

    public var derBytes: [UInt8]

    public init(pemString: String) throws {
        var pemString = pemString.utf8[...]

        guard let document = try pemString.readNextPEMDocument()?.decode() else {
            throw ASN1Error.invalidPEMDocument(reason: "could not find PEM start marker")
        }
        guard try pemString.readNextPEMDocument() == nil else {
            throw ASN1Error.invalidPEMDocument(reason: "Multiple PEMDocuments found")
        }

        self = document
    }

    public init(type: String, derBytes: [UInt8]) {
        self.discriminator = type
        self.derBytes = derBytes
    }
}

extension PEMDocument {
    public static func parseMultiple(pemString: String) throws -> [PEMDocument] {
        var pemString = pemString.utf8[...]
        var pemDocuments = [PEMDocument]()
        while let lazyPEMDocument = try pemString.readNextPEMDocument() {
            pemDocuments.append(try lazyPEMDocument.decode())
        }
        return pemDocuments
    }
}

struct LazyPEMDocument {
    var discriminator: Substring.UTF8View
    var base64EncodedDERString: String
}

extension Substring.UTF8View {
    fileprivate var offsetNewLine: Index? {
        if self.starts(with: LineEnding.LF.utf8) {
            return self.index(after: self.startIndex)
        }
        if self.starts(with: LineEnding.CRLF.utf8) {
            return self.index(self.startIndex, offsetBy: 2)
        }
        return nil
    }

    fileprivate mutating func readNextPEMDocument() throws -> LazyPEMDocument? {
        guard
            let (
                beginDiscriminatorPrefix,
                beginDiscriminatorInfix,
                beginDiscriminatorSuffix
            ) = self.firstRangesOf(
                prefix: "-----BEGIN ",
                suffix: "-----"
            ),
            let messageStart = self[beginDiscriminatorSuffix.upperBound...].offsetNewLine
        else {
            return nil
        }
        let beginDiscriminator = self[beginDiscriminatorInfix]

        guard
            let (
                endDiscriminatorPrefix,
                endDiscriminatorInfix,
                endDiscriminatorSuffix
            ) = self[beginDiscriminatorSuffix.upperBound...].firstRangesOf(
                prefix: "-----END ",
                suffix: "-----"
            )
        else {
            let pemBegin = self[beginDiscriminatorPrefix.lowerBound..<beginDiscriminatorSuffix.upperBound]
            let pemEnd = "-----END \(beginDiscriminator)-----"
            throw ASN1Error.invalidPEMDocument(
                reason: "PEMDocument has \(String(reflecting: String(pemBegin))) but not \(String(reflecting: pemEnd))"
            )
        }
        let endDiscriminator = self[endDiscriminatorInfix]

        guard beginDiscriminator.elementsEqual(endDiscriminator) else {
            throw ASN1Error.invalidPEMDocument(
                reason:
                    "PEMDocument begin and end discriminator don't match. BEGIN: \(String(reflecting: String(beginDiscriminator))). END: \(String(reflecting: String(endDiscriminator)))"
            )
        }

        let base64EncodedDERString = self[messageStart..<endDiscriminatorPrefix.lowerBound]

        let strippedBase64EncodedDERString = try base64EncodedDERString.base64EncodedStringRemovingLineEndings()

        self = self[endDiscriminatorSuffix.upperBound...]

        return LazyPEMDocument(
            discriminator: beginDiscriminator,
            base64EncodedDERString: strippedBase64EncodedDERString
        )
    }

    private func base64EncodedStringRemovingLineEndings() throws -> String {
        var message = self

        var base64EncodedString = String()
        base64EncodedString.reserveCapacity(message.count)

        while !message.isEmpty {
            guard let lineFeed = message.firstIndex(of: UInt8(ascii: "\n")) else {
                throw ASN1Error.invalidPEMDocument(reason: "PEMDocument has incorrect line lengths")
            }

            var line = message[..<lineFeed]
            message = message[message.index(after: lineFeed)...]

            if line.last == UInt8(ascii: "\r") {
                line = line.dropLast()
            }

            let lineLength = line.count
            let minimumLineLength = message.isEmpty ? 1 : PEMDocument.lineLength
            let maximumLineLength = PEMDocument.lineLength

            guard lineLength >= minimumLineLength, lineLength <= maximumLineLength else {
                throw ASN1Error.invalidPEMDocument(reason: "PEMDocument has incorrect line lengths")
            }

            base64EncodedString.append(contentsOf: Substring(line))
        }

        return base64EncodedString
    }
}

extension Substring.UTF8View {
    func firstRangesOf(
        `prefix`: Substring,
        suffix: Substring
    ) -> (
        prefix: Range<Index>,
        infix: Range<Index>,
        suffix: Range<Index>
    )? {
        self.firstRangesOf(prefix: `prefix`.utf8, suffix: suffix.utf8)
    }

    func firstRangesOf(
        `prefix`: Self,
        suffix: Self
    ) -> (
        prefix: Range<Index>,
        infix: Range<Index>,
        suffix: Range<Index>
    )? {
        guard
            let prefixRange = self.firstRange(of: `prefix`),
            let suffixRange = self[prefixRange.upperBound...].firstRange(of: suffix)
        else {
            return nil
        }
        return (
            prefix: prefixRange,
            infix: prefixRange.upperBound..<suffixRange.lowerBound,
            suffix: suffixRange
        )
    }

    func firstRange(of other: Self) -> Range<Index>? {
        guard let first = other.first else {
            return self.startIndex..<self.startIndex
        }
        let otherWithoutFirst = other.dropFirst()

        var currentSearchRange = self
        while currentSearchRange.count >= other.count {
            guard let firstIndexOfOther = currentSearchRange.firstIndex(of: first) else {
                return nil
            }
            let secondIndexOfOther = currentSearchRange.index(after: firstIndexOfOther)
            guard
                let searchEndIndex = currentSearchRange.index(
                    firstIndexOfOther,
                    offsetBy: other.count,
                    limitedBy: currentSearchRange.endIndex
                )
            else {
                return nil
            }
            if currentSearchRange[secondIndexOfOther..<searchEndIndex].elementsEqual(otherWithoutFirst) {
                return firstIndexOfOther..<searchEndIndex
            } else {
                currentSearchRange = self[secondIndexOfOther...]
            }
        }
        return nil
    }
}

enum LineEnding {
}

extension PEMDocument {
    fileprivate static let lineLength = 64

    public var pemString: String {
        var encoded = String.base64(self.derBytes.lazy.map(Byte.init(bitPattern:)))[...]
        let pemLineCount = (encoded.utf8.count + Self.lineLength) / Self.lineLength
        var pemLines = [Substring]()
        pemLines.reserveCapacity(pemLineCount + 2)

        pemLines.append("-----BEGIN \(self.discriminator)-----")

        while encoded.count > 0 {
            let prefixIndex =
                encoded.index(encoded.startIndex, offsetBy: Self.lineLength, limitedBy: encoded.endIndex)
                ?? encoded.endIndex
            pemLines.append(encoded[..<prefixIndex])
            encoded = encoded[prefixIndex...]
        }

        pemLines.append("-----END \(self.discriminator)-----")

        return pemLines.joined(separator: "\n")
    }
}

extension LazyPEMDocument {

    func decode() throws -> PEMDocument {
        guard let type = String(self.discriminator) else {
            throw ASN1Error.invalidPEMDocument(reason: "discriminator is not valid UTF-8")
        }

        let strictness = IETF.RFC.`4648`.Strictness(rejectWhitespace: true, rejectNonzeroTrailingBits: false)
        guard let bytes = IETF.RFC.`4648`.Base64.decode(self.base64EncodedDERString, strictness: strictness) else {
            throw ASN1Error.invalidPEMDocument(reason: "PEMDocument not correctly base64 encoded")
        }

        if bytes.isEmpty {
            throw ASN1Error.invalidPEMDocument(reason: "PEMDocument has an empty body")
        }

        let derBytes = bytes.map(\.bitPattern)
        return PEMDocument(type: type, derBytes: derBytes)
    }
}

extension LineEnding {
    static let LF = "\n"
    static let CRLF = "\r\n"
}
