// ===----------------------------------------------------------------------===//
//
// This source file is part of the SwiftASN1 open source project
//
// Copyright (c) 2019-2023 Apple Inc. and the SwiftASN1 project authors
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

public enum BER {}

@available(*, unavailable)
extension BER: Sendable {}

extension BER {
    public static func parse(_ data: [UInt8]) throws -> ASN1Node {
        try parse(data[...])
    }

    public static func parse(_ data: ArraySlice<UInt8>) throws -> ASN1Node {
        try ASN1Error.converting { () throws(ISO.`8824`.`1`.Error) in
            try ASN1Node(ISO.`8825`.`1`.BER.parse(data))
        }
    }
}

extension BER {
    public static func sequence<T>(
        _ node: ASN1Node,
        identifier: ASN1Identifier,
        _ builder: (inout ASN1NodeCollection.Iterator) throws -> T
    ) throws -> T {
        try DER.sequence(node, identifier: identifier, builder)
    }

    public static func sequence<T: BERParseable>(
        of: T.Type = T.self,
        identifier: ASN1Identifier,
        rootNode: ASN1Node
    ) throws -> [T] {
        try self.sequence(rootNode, identifier: identifier) { nodes in
            try nodes.readRemaining { try T(berEncoded: $0) }
        }
    }

    public static func sequence<T: BERParseable>(
        of: T.Type = T.self,
        identifier: ASN1Identifier,
        nodes: inout ASN1NodeCollection.Iterator
    ) throws -> [T] {
        guard let node = nodes.next() else {
            throw ASN1Error.invalidASN1Object(
                reason: "No sequence node available for \(T.self) and identifier \(identifier)"
            )
        }

        return try sequence(of: T.self, identifier: identifier, rootNode: node)
    }

    public static func set<T>(
        _ node: ASN1Node,
        identifier: ASN1Identifier,
        _ builder: (inout ASN1NodeCollection.Iterator) throws -> T
    ) throws -> T {
        try sequence(node, identifier: identifier, builder)
    }

    public static func set<T: BERParseable>(
        of: T.Type = T.self,
        identifier: ASN1Identifier,
        nodes: inout ASN1NodeCollection.Iterator
    ) throws -> [T] {
        guard let node = nodes.next() else {
            throw ASN1Error.invalidASN1Object(
                reason: "No set node available for \(T.self) and identifier \(identifier)"
            )
        }

        return try Self.set(of: T.self, identifier: identifier, rootNode: node)
    }

    public static func set<T: BERParseable>(
        of type: T.Type = T.self,
        identifier: ASN1Identifier,
        rootNode: ASN1Node
    ) throws -> [T] {
        try self.lazySet(of: type, identifier: identifier, rootNode: rootNode).map { try $0.get() }
    }

    public static func lazySet<T: BERParseable>(
        of: T.Type = T.self,
        identifier: ASN1Identifier,
        rootNode: ASN1Node
    ) throws -> BER.LazySetOfSequence<T> {
        let nodes = try ASN1Error.converting { () throws(ISO.`8824`.`1`.Error) in
            try ISO.`8825`.`1`.BER.lazySet(of: UnreadNode.self, identifier: identifier.base, rootNode: rootNode.base)
        }
        return BER.LazySetOfSequence(wrapped: nodes) { try T(berEncoded: $0) }
    }
}

extension BER {
    public typealias LazySetOfSequence = ASN1.LazySetOfSequence
}

extension BER {
    public static func optionalExplicitlyTagged<T>(
        _ nodes: inout ASN1NodeCollection.Iterator,
        tagNumber: UInt,
        tagClass: ASN1Identifier.TagClass,
        _ builder: (ASN1Node) throws -> T
    ) throws -> T? {
        try DER.optionalExplicitlyTagged(&nodes, tagNumber: tagNumber, tagClass: tagClass, builder)
    }
}

extension BER {
    public static func optionalImplicitlyTagged<T: DERImplicitlyTaggable>(
        _ nodes: inout ASN1NodeCollection.Iterator,
        tag: ASN1Identifier = T.defaultIdentifier
    ) throws -> T? {
        try DER.optionalImplicitlyTagged(&nodes, tag: tag)
    }

    public static func optionalImplicitlyTagged<Result>(
        _ nodes: inout ASN1NodeCollection.Iterator,
        tagNumber: UInt,
        tagClass: ASN1Identifier.TagClass,
        _ builder: (ASN1Node) throws -> Result
    ) rethrows -> Result? {
        try DER.optionalImplicitlyTagged(&nodes, tagNumber: tagNumber, tagClass: tagClass, builder)
    }
}

extension BER {
    public static func decodeDefault<T: BERParseable & Equatable>(
        _ nodes: inout ASN1NodeCollection.Iterator,
        identifier: ASN1Identifier,
        defaultValue: T,
        _ builder: (ASN1Node) throws -> T
    ) throws -> T {
        try optionalImplicitlyTagged(
            &nodes,
            tagNumber: identifier.tagNumber,
            tagClass: identifier.tagClass,
            builder
        ) ?? defaultValue
    }

    public static func decodeDefault<T: BERParseable & Equatable>(
        _ nodes: inout ASN1NodeCollection.Iterator,
        identifier: ASN1Identifier,
        defaultValue: T
    ) throws -> T {
        try Self.decodeDefault(&nodes, identifier: identifier, defaultValue: defaultValue) {
            try T(berEncoded: $0)
        }
    }

    public static func decodeDefault<T: BERImplicitlyTaggable & Equatable>(
        _ nodes: inout ASN1NodeCollection.Iterator,
        defaultValue: T
    ) throws -> T {
        try Self.decodeDefault(&nodes, identifier: T.defaultIdentifier, defaultValue: defaultValue)
    }

    public static func decodeDefaultExplicitlyTagged<T: BERParseable & Equatable>(
        _ nodes: inout ASN1NodeCollection.Iterator,
        tagNumber: UInt,
        tagClass: ASN1Identifier.TagClass,
        defaultValue: T,
        _ builder: (ASN1Node) throws -> T
    ) throws -> T {
        try optionalExplicitlyTagged(&nodes, tagNumber: tagNumber, tagClass: tagClass, builder) ?? defaultValue
    }

    public static func decodeDefaultExplicitlyTagged<T: BERParseable & Equatable>(
        _ nodes: inout ASN1NodeCollection.Iterator,
        tagNumber: UInt,
        tagClass: ASN1Identifier.TagClass,
        defaultValue: T
    ) throws -> T {
        try Self.decodeDefaultExplicitlyTagged(
            &nodes,
            tagNumber: tagNumber,
            tagClass: tagClass,
            defaultValue: defaultValue
        ) {
            try T(berEncoded: $0)
        }
    }
}

extension BER {
    public static func explicitlyTagged<T>(
        _ nodes: inout ASN1NodeCollection.Iterator,
        tagNumber: UInt,
        tagClass: ASN1Identifier.TagClass,
        _ builder: (ASN1Node) throws -> T
    ) throws -> T {
        try DER.explicitlyTagged(&nodes, tagNumber: tagNumber, tagClass: tagClass, builder)
    }

    public static func explicitlyTagged<T>(
        _ node: ASN1Node,
        tagNumber: UInt,
        tagClass: ASN1Identifier.TagClass,
        _ builder: (ASN1Node) throws -> T
    ) throws -> T {
        try DER.explicitlyTagged(node, tagNumber: tagNumber, tagClass: tagClass, builder)
    }
}
