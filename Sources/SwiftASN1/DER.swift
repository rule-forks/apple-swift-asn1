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

public enum DER {}

@available(*, unavailable)
extension DER: Sendable {}

extension DER {
    public static func sequence<T>(
        _ node: ASN1Node,
        identifier: ASN1Identifier,
        _ builder: (inout ASN1NodeCollection.Iterator) throws -> T
    ) throws -> T {
        try Thrown.unwrapping { () throws(Thrown) in
            try ISO.`8825`.`1`.DER.sequence(node.base, identifier: identifier.base) { nodes throws(Thrown) in
                var iterator = ASN1NodeCollection.Iterator(nodes)
                defer { nodes = iterator.base }
                return try Thrown.wrapping { try builder(&iterator) }
            }
        }
    }

    public static func sequence<T: DERParseable>(
        of: T.Type = T.self,
        identifier: ASN1Identifier,
        rootNode: ASN1Node
    ) throws -> [T] {
        try self.sequence(rootNode, identifier: identifier) { nodes in
            try nodes.readRemaining { try T(derEncoded: $0) }
        }
    }

    public static func sequence<T: DERParseable>(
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

    public static func set<T: DERParseable>(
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

    public static func set<T: DERParseable>(
        of type: T.Type = T.self,
        identifier: ASN1Identifier,
        rootNode: ASN1Node
    ) throws -> [T] {
        try self.lazySet(of: type, identifier: identifier, rootNode: rootNode).map { try $0.get() }
    }

    public static func lazySet<T: DERParseable>(
        of: T.Type = T.self,
        identifier: ASN1Identifier,
        rootNode: ASN1Node
    ) throws -> DER.LazySetOfSequence<T> {
        let nodes = try ASN1Error.converting { () throws(ISO.`8824`.`1`.Error) in
            try ISO.`8825`.`1`.DER.lazySet(of: UnreadNode.self, identifier: identifier.base, rootNode: rootNode.base)
        }
        return DER.LazySetOfSequence(wrapped: nodes) { try T(derEncoded: $0) }
    }
}

extension ASN1NodeCollection.Iterator {
    mutating func readRemaining<T>(_ read: (ASN1Node) throws -> T) throws -> [T] {
        var elements: [T] = []
        while let node = self.next() {
            try elements.append(read(node))
        }
        return elements
    }
}

extension DER {
    public typealias LazySetOfSequence = ASN1.LazySetOfSequence
}

extension DER {
    public static func optionalExplicitlyTagged<T>(
        _ nodes: inout ASN1NodeCollection.Iterator,
        tagNumber: UInt,
        tagClass: ASN1Identifier.TagClass,
        _ builder: (ASN1Node) throws -> T
    ) throws -> T? {
        try Thrown.unwrapping { () throws(Thrown) in
            try ISO.`8825`.`1`.DER.optionalExplicitlyTagged(
                &nodes.base,
                tagNumber: tagNumber,
                tagClass: tagClass.base
            ) { node throws(Thrown) in
                try Thrown.wrapping { try builder(ASN1Node(node)) }
            }
        }
    }
}

extension DER {
    public static func optionalImplicitlyTagged<T: DERImplicitlyTaggable>(
        _ nodes: inout ASN1NodeCollection.Iterator,
        tag: ASN1Identifier = T.defaultIdentifier
    ) throws -> T? {
        try self.optionalImplicitlyTagged(&nodes, tagNumber: tag.tagNumber, tagClass: tag.tagClass) {
            try T(derEncoded: $0, withIdentifier: tag)
        }
    }

    public static func optionalImplicitlyTagged<Result>(
        _ nodes: inout ASN1NodeCollection.Iterator,
        tagNumber: UInt,
        tagClass: ASN1Identifier.TagClass,
        _ builder: (ASN1Node) throws -> Result
    ) rethrows -> Result? {
        try ISO.`8825`.`1`.DER.optionalImplicitlyTagged(
            &nodes.base,
            tagNumber: tagNumber,
            tagClass: tagClass.base
        ) { node in
            try builder(ASN1Node(node))
        }
    }
}

extension DER {
    public static func decodeDefault<T: DERParseable & Equatable>(
        _ nodes: inout ASN1NodeCollection.Iterator,
        identifier: ASN1Identifier,
        defaultValue: T,
        _ builder: (ASN1Node) throws -> T
    ) throws -> T {
        guard
            let parsed = try optionalImplicitlyTagged(
                &nodes,
                tagNumber: identifier.tagNumber,
                tagClass: identifier.tagClass,
                builder
            )
        else {
            return defaultValue
        }
        guard parsed != defaultValue else {
            throw ASN1Error.invalidASN1Object(
                reason:
                    "DEFAULT for \(T.self) with identifier \(identifier) present in DER but encoded at default value \(defaultValue)"
            )
        }
        return parsed
    }

    public static func decodeDefault<T: DERParseable & Equatable>(
        _ nodes: inout ASN1NodeCollection.Iterator,
        identifier: ASN1Identifier,
        defaultValue: T
    ) throws -> T {
        try Self.decodeDefault(&nodes, identifier: identifier, defaultValue: defaultValue) {
            try T(derEncoded: $0)
        }
    }

    public static func decodeDefault<T: DERImplicitlyTaggable & Equatable>(
        _ nodes: inout ASN1NodeCollection.Iterator,
        defaultValue: T
    ) throws -> T {
        try Self.decodeDefault(&nodes, identifier: T.defaultIdentifier, defaultValue: defaultValue)
    }

    public static func decodeDefaultExplicitlyTagged<T: DERParseable & Equatable>(
        _ nodes: inout ASN1NodeCollection.Iterator,
        tagNumber: UInt,
        tagClass: ASN1Identifier.TagClass,
        defaultValue: T,
        _ builder: (ASN1Node) throws -> T
    ) throws -> T {
        guard let result = try optionalExplicitlyTagged(&nodes, tagNumber: tagNumber, tagClass: tagClass, builder)
        else {
            return defaultValue
        }
        guard result != defaultValue else {
            throw ASN1Error.invalidASN1Object(
                reason:
                    "DEFAULT for \(T.self) with tag number \(tagNumber) and class \(tagClass) present in DER but encoded at default value \(defaultValue)"
            )
        }
        return result
    }

    public static func decodeDefaultExplicitlyTagged<T: DERParseable & Equatable>(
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
            try T(derEncoded: $0)
        }
    }
}

extension DER {
    public static func explicitlyTagged<T>(
        _ nodes: inout ASN1NodeCollection.Iterator,
        tagNumber: UInt,
        tagClass: ASN1Identifier.TagClass,
        _ builder: (ASN1Node) throws -> T
    ) throws -> T {
        try Thrown.unwrapping { () throws(Thrown) in
            try ISO.`8825`.`1`.DER.explicitlyTagged(
                &nodes.base,
                tagNumber: tagNumber,
                tagClass: tagClass.base
            ) { node throws(Thrown) in
                try Thrown.wrapping { try builder(ASN1Node(node)) }
            }
        }
    }

    public static func explicitlyTagged<T>(
        _ node: ASN1Node,
        tagNumber: UInt,
        tagClass: ASN1Identifier.TagClass,
        _ builder: (ASN1Node) throws -> T
    ) throws -> T {
        try Thrown.unwrapping { () throws(Thrown) in
            try ISO.`8825`.`1`.DER.explicitlyTagged(
                node.base,
                tagNumber: tagNumber,
                tagClass: tagClass.base
            ) { node throws(Thrown) in
                try Thrown.wrapping { try builder(ASN1Node(node)) }
            }
        }
    }
}

extension DER {
    public static func parse(_ data: [UInt8]) throws -> ASN1Node {
        try parse(data[...])
    }

    public static func parse(_ data: ArraySlice<UInt8>) throws -> ASN1Node {
        try ASN1Error.converting { () throws(ISO.`8824`.`1`.Error) in
            try ASN1Node(ISO.`8825`.`1`.DER.parse(data))
        }
    }
}
