// ===----------------------------------------------------------------------===//
//
// This source file is part of the SwiftASN1 open source project
//
// Copyright (c) 2021 Apple Inc. and the SwiftASN1 project authors
// Licensed under Apache License v2.0
//
// See LICENSE.txt for license information
// See CONTRIBUTORS.txt for the list of SwiftASN1 project authors
//
// SPDX-License-Identifier: Apache-2.0
//
// ===----------------------------------------------------------------------===//

// Changed by rule-forks from the original. The changes are in the history of this repository.

public struct ASN1Any: DERParseable, BERParseable, DERSerializable, BERSerializable, Hashable, Sendable {
    fileprivate let serializedBytes: ArraySlice<UInt8>

    public init<ASN1Type: DERSerializable>(erasing: ASN1Type) throws {
        var serializer = DER.Serializer()
        try erasing.serialize(into: &serializer)
        self.serializedBytes = serializer.serializedBytes[...]
    }

    public init<ASN1Type: DERImplicitlyTaggable>(erasing: ASN1Type, withIdentifier identifier: ASN1Identifier) throws {
        var serializer = DER.Serializer()
        try erasing.serialize(into: &serializer, withIdentifier: identifier)
        self.serializedBytes = serializer.serializedBytes[...]
    }

    public init(derEncoded rootNode: ASN1Node) {
        var serializer = DER.Serializer()
        serializer.serialize(rootNode)
        self.serializedBytes = serializer.serializedBytes[...]
    }

    public init(berEncoded rootNode: ASN1Node) {
        self = .init(derEncoded: rootNode)
    }
}

extension ASN1Any: CustomStringConvertible {
    public var description: String {
        "ASN1Any(\(self.serializedBytes))"
    }
}

extension DERParseable {
    public init(asn1Any: ASN1Any) throws {
        try self.init(derEncoded: asn1Any.serializedBytes)
    }
}

extension DERImplicitlyTaggable {
    public init(asn1Any: ASN1Any, withIdentifier identifier: ASN1Identifier) throws {
        try self.init(derEncoded: asn1Any.serializedBytes, withIdentifier: identifier)
    }
}

extension BERParseable {
    public init(berASN1Any: ASN1Any) throws {
        try self.init(berEncoded: berASN1Any.serializedBytes)
    }
}

extension BERImplicitlyTaggable {
    public init(berASN1Any: ASN1Any, withIdentifier identifier: ASN1Identifier) throws {
        try self.init(berEncoded: berASN1Any.serializedBytes, withIdentifier: identifier)
    }
}

extension ASN1Any {

    public func serialize(into coder: inout DER.Serializer) throws {
        coder.serializeRawBytes(self.serializedBytes)
    }
}
