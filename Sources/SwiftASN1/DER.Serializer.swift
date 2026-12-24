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

extension DER {
    public struct Serializer: Sendable {
        var base = ISO.`8825`.`1`.DER.Serializer()

        public var serializedBytes: [UInt8] {
            self.base.serializedBytes
        }

        public init() {}

        public mutating func appendPrimitiveNode(
            identifier: ASN1Identifier,
            _ contentWriter: (inout [UInt8]) throws -> Void
        ) rethrows {
            try self.base.appendPrimitiveNode(identifier: identifier.base, contentWriter)
        }

        public mutating func appendConstructedNode(
            identifier: ASN1Identifier,
            _ contentWriter: (inout Serializer) throws -> Void
        ) rethrows {
            try self.base.appendConstructedNode(identifier: identifier.base) { base in
                var serializer = Serializer()
                swap(&serializer.base, &base)
                defer { swap(&serializer.base, &base) }
                try contentWriter(&serializer)
            }
        }

        public mutating func serialize<T: DERSerializable>(_ node: T) throws {
            try node.serialize(into: &self)
        }

        public mutating func serialize<T: DERSerializable>(
            _ node: T,
            explicitlyTaggedWithTagNumber tagNumber: UInt,
            tagClass: ASN1Identifier.TagClass
        ) throws {
            let identifier = ASN1Identifier(tagWithNumber: tagNumber, tagClass: tagClass)
            return try self.serialize(node, explicitlyTaggedWithIdentifier: identifier)
        }

        public mutating func serialize<T: DERSerializable>(
            _ node: T,
            explicitlyTaggedWithIdentifier identifier: ASN1Identifier
        ) throws {
            try self.appendConstructedNode(identifier: identifier) { coder in
                try coder.serialize(node)
            }
        }

        public mutating func serializeOptionalImplicitlyTagged<T: DERSerializable>(_ node: T?) throws {
            if let node {
                try self.serialize(node)
            }
        }

        public mutating func serializeOptionalImplicitlyTagged<T: DERImplicitlyTaggable>(
            _ node: T?,
            withIdentifier identifier: ASN1Identifier
        ) throws {
            if let node {
                try node.serialize(into: &self, withIdentifier: identifier)
            }
        }

        public mutating func serialize(
            explicitlyTaggedWithTagNumber tagNumber: UInt,
            tagClass: ASN1Identifier.TagClass,
            _ block: (inout Serializer) throws -> Void
        ) rethrows {
            let identifier = ASN1Identifier(tagWithNumber: tagNumber, tagClass: tagClass)
            try self.appendConstructedNode(identifier: identifier, block)
        }

        public mutating func serializeSequenceOf<Elements: Swift.Sequence>(
            _ elements: Elements,
            identifier: ASN1Identifier = .sequence
        ) throws where Elements.Element: DERSerializable {
            try self.appendConstructedNode(identifier: identifier) { coder in
                for element in elements {
                    try coder.serialize(element)
                }
            }
        }

        public mutating func serializeSetOf<Elements: Swift.Sequence>(
            _ elements: Elements,
            identifier: ASN1Identifier = .set
        ) throws where Elements.Element: DERSerializable {
            var intermediateSerializer = DER.Serializer()
            var ends: [Int] = []
            for element in elements {
                try intermediateSerializer.serialize(element)
                ends.append(intermediateSerializer.serializedBytes.endIndex)
            }
            let serializedBytes = intermediateSerializer.serializedBytes
            let encodedElements = zip([0] + ends, ends).map { start, end in
                EncodedBytes(bytes: serializedBytes[start..<end])
            }
            try ASN1Error.converting { () throws(ISO.`8824`.`1`.Error) in
                try base.serializeSetOf(encodedElements, identifier: identifier.base)
            }
        }

        public mutating func serialize(_ node: ASN1Node) {
            self.base.serialize(node.base)
        }

        public mutating func serializeRawBytes<Bytes: Swift.Sequence>(_ bytes: Bytes) where Bytes.Element == UInt8 {
            self.base.serializeRawBytes(bytes)
        }
    }
}
