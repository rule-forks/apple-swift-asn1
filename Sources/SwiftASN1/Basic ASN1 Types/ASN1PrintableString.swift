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

import ISO_8824_1
import ISO_8825_1

public struct ASN1PrintableString: DERImplicitlyTaggable, BERImplicitlyTaggable, Hashable, Sendable,
    ExpressibleByStringLiteral
{
    private var base: ISO.`8824`.`1`.PrintableString

    public init(derEncoded node: ASN1Node, withIdentifier identifier: ASN1Identifier) throws {
        self.base = try .init(reading: node, as: identifier)
    }

    public init(berEncoded node: ASN1Node, withIdentifier identifier: ASN1Identifier) throws {
        self.base = try .init(readingBER: node, as: identifier)
    }

    public init(contentBytes: ArraySlice<UInt8>) throws {
        self.base = try ASN1Error.converting { () throws(ISO.`8824`.`1`.Error) in
            try ISO.`8824`.`1`.PrintableString(contentBytes: contentBytes)
        }
    }

    public init(stringLiteral value: StringLiteralType) {
        self.base = ISO.`8824`.`1`.PrintableString(stringLiteral: value)
    }

    public init(_ string: String) throws {
        try self.init(contentBytes: ArraySlice(string.utf8))
    }
}

extension ASN1PrintableString {

    public static var defaultIdentifier: ASN1Identifier {
        .printableString
    }

    public var bytes: ArraySlice<UInt8> {
        get { self.base.bytes }
        set { self.base.bytes = newValue }
    }

    public func serialize(into coder: inout DER.Serializer, withIdentifier identifier: ASN1Identifier) throws {
        try self.base.write(into: &coder, as: identifier)
    }

    @safe
    public func withUnsafeBytes<R>(_ body: (UnsafeRawBufferPointer) throws -> R) rethrows -> R {
        try self.bytes.withUnsafeBytes(body)
    }
}
