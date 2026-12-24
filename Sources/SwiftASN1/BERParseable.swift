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

public protocol BERParseable: DERParseable {
    init(berEncoded node: ASN1Node) throws
}

extension BERParseable {
    public init(berEncoded node: ASN1Node) throws {
        self = try .init(derEncoded: node)
    }

    public init(berEncoded sequenceNodeIterator: inout ASN1NodeCollection.Iterator) throws {
        guard let node = sequenceNodeIterator.next() else {
            throw ASN1Error.invalidASN1Object(reason: "Unable to decode \(Self.self), no ASN.1 nodes to decode")
        }

        self = try .init(berEncoded: node)
    }

    public init(berEncoded: [UInt8]) throws {
        self = try .init(berEncoded: BER.parse(berEncoded))
    }

    public init(berEncoded: ArraySlice<UInt8>) throws {
        self = try .init(berEncoded: BER.parse(berEncoded))
    }
}
