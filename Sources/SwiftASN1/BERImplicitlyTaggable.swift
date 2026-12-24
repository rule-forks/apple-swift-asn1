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

public protocol BERImplicitlyTaggable: BERParseable, BERSerializable, DERImplicitlyTaggable {
    static var defaultIdentifier: ASN1Identifier { get }

    init(berEncoded: ASN1Node, withIdentifier identifier: ASN1Identifier) throws
}

extension BERImplicitlyTaggable {
    public init(
        berEncoded sequenceNodeIterator: inout ASN1NodeCollection.Iterator,
        withIdentifier identifier: ASN1Identifier = Self.defaultIdentifier
    ) throws {
        guard let node = sequenceNodeIterator.next() else {
            throw ASN1Error.invalidASN1Object(reason: "Unable to decode \(Self.self), no ASN.1 nodes to decode")
        }

        self = try .init(berEncoded: node, withIdentifier: identifier)
    }

    public init(berEncoded: [UInt8], withIdentifier identifier: ASN1Identifier = Self.defaultIdentifier) throws {
        self = try .init(berEncoded: BER.parse(berEncoded), withIdentifier: identifier)
    }

    public init(
        berEncoded: ArraySlice<UInt8>,
        withIdentifier identifier: ASN1Identifier = Self.defaultIdentifier
    ) throws {
        self = try .init(berEncoded: BER.parse(berEncoded), withIdentifier: identifier)
    }

    public init(berEncoded: ASN1Node) throws {
        try self.init(berEncoded: berEncoded, withIdentifier: Self.defaultIdentifier)
    }
}
