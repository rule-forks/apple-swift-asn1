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

public struct ASN1ObjectIdentifier: DERImplicitlyTaggable, BERImplicitlyTaggable {

    private var base: ISO.`8824`.`1`.ObjectIdentifier

    init(_ base: ISO.`8824`.`1`.ObjectIdentifier) {
        self.base = base
    }

    public init(derEncoded node: ASN1Node, withIdentifier identifier: ASN1Identifier) throws {
        self.base = try .init(reading: node, as: identifier)
    }

    public init(berEncoded node: ASN1Node, withIdentifier identifier: ASN1Identifier) throws {
        self = try .init(derEncoded: node, withIdentifier: identifier)
    }
}

extension ASN1ObjectIdentifier: Hashable {}

extension ASN1ObjectIdentifier: Sendable {}

extension ASN1ObjectIdentifier {
    public init(elements: some Swift.Collection<UInt>) throws {
        var components = Array(elements)
        if components.count >= 2 {
            let first = components[0] * 40 + components[1]
            let root = min(first / 40, 2)
            components.replaceSubrange(0..<2, with: [root, first - root * 40])
        }
        self.base = try ASN1Error.converting { () throws(ISO.`8824`.`1`.Error) in
            try ISO.`8824`.`1`.ObjectIdentifier(elements: components)
        }
    }
}

extension ASN1ObjectIdentifier: ExpressibleByStringLiteral {
    public init(stringLiteral dotRepresentation: String) {
        self = ASN1Error.trapping { try Self(dotRepresentation: dotRepresentation) }
    }

    public init(dotRepresentation: Substring) throws {
        let octetArray = dotRepresentation.utf8.split(
            separator: UInt8(ascii: "."),
            omittingEmptySubsequences: false
        )
        try self.init(
            elements: octetArray.map { octet in
                guard let uintOctet = UInt(Substring(octet)) else {
                    throw ASN1Error.invalidStringRepresentation(reason: "Invalid octet in OID")
                }
                return uintOctet
            }
        )
    }

    public init(dotRepresentation: String) throws {
        try self.init(dotRepresentation: Substring(dotRepresentation))
    }
}

extension ASN1ObjectIdentifier: ExpressibleByArrayLiteral {
    public init(arrayLiteral elements: UInt...) {
        self = ASN1Error.trapping { try Self(elements: elements) }
    }
}

extension ASN1ObjectIdentifier: CustomStringConvertible {
    public var description: String {
        self.oidComponents.map { String($0) }.joined(separator: ".")
    }
}

extension ASN1ObjectIdentifier {
    public static var defaultIdentifier: ASN1Identifier {
        .objectIdentifier
    }

    public var oidComponents: [UInt] {
        var components = self.base.oidComponents
        let first = components[0] * 40 + components[1]
        components.replaceSubrange(0..<2, with: [first / 40, first % 40])
        return components
    }

    public func serialize(into coder: inout DER.Serializer, withIdentifier identifier: ASN1Identifier) throws {
        try self.base.write(into: &coder, as: identifier)
    }
}
