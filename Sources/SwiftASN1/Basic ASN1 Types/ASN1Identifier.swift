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

public struct ASN1Identifier {
    var base: ISO.`8824`.`1`.Identifier

    init(_ base: ISO.`8824`.`1`.Identifier) {
        self.base = base
    }

    public var tagNumber: UInt {
        get { self.base.tagNumber }
        set { self.base.tagNumber = newValue }
    }

    public var tagClass: TagClass {
        get { TagClass(self.base.tagClass) }
        set { self.base.tagClass = newValue.base }
    }

    public enum TagClass: Hashable, Sendable {
        case universal
        case application
        case contextSpecific
        case `private`

        init(_ base: ISO.`8824`.`1`.Identifier.Class) {
            switch base {
            case .universal: self = .universal
            case .application: self = .application
            case .contextSpecific: self = .contextSpecific
            case .private: self = .private
            }
        }

        var base: ISO.`8824`.`1`.Identifier.Class {
            switch self {
            case .universal: .universal
            case .application: .application
            case .contextSpecific: .contextSpecific
            case .private: .private
            }
        }
    }

    public init(tagWithNumber number: UInt, tagClass: TagClass) {
        self.base = ISO.`8824`.`1`.Identifier(tagWithNumber: number, tagClass: tagClass.base)
    }
}

extension ASN1Identifier {
    public static let objectIdentifier = ASN1Identifier(ISO.`8824`.`1`.Identifier.objectIdentifier)

    public static let bitString = ASN1Identifier(ISO.`8824`.`1`.Identifier.bitString)

    public static let octetString = ASN1Identifier(ISO.`8824`.`1`.Identifier.octetString)

    public static let integer = ASN1Identifier(ISO.`8824`.`1`.Identifier.integer)

    public static let sequence = ASN1Identifier(ISO.`8824`.`1`.Identifier.sequence)

    public static let set = ASN1Identifier(ISO.`8824`.`1`.Identifier.set)

    public static let null = ASN1Identifier(ISO.`8824`.`1`.Identifier.null)

    public static let boolean = ASN1Identifier(ISO.`8824`.`1`.Identifier.boolean)

    public static let enumerated = ASN1Identifier(ISO.`8824`.`1`.Identifier.enumerated)

    public static let utf8String = ASN1Identifier(ISO.`8824`.`1`.Identifier.utf8String)

    public static let numericString = ASN1Identifier(ISO.`8824`.`1`.Identifier.numericString)

    public static let printableString = ASN1Identifier(ISO.`8824`.`1`.Identifier.printableString)

    public static let teletexString = ASN1Identifier(ISO.`8824`.`1`.Identifier.teletexString)

    public static let videotexString = ASN1Identifier(ISO.`8824`.`1`.Identifier.videotexString)

    public static let ia5String = ASN1Identifier(ISO.`8824`.`1`.Identifier.ia5String)

    public static let graphicString = ASN1Identifier(ISO.`8824`.`1`.Identifier.graphicString)

    public static let visibleString = ASN1Identifier(ISO.`8824`.`1`.Identifier.visibleString)

    public static let generalString = ASN1Identifier(ISO.`8824`.`1`.Identifier.generalString)

    public static let universalString = ASN1Identifier(ISO.`8824`.`1`.Identifier.universalString)

    public static let bmpString = ASN1Identifier(ISO.`8824`.`1`.Identifier.bmpString)

    public static let generalizedTime = ASN1Identifier(ISO.`8824`.`1`.Identifier.generalizedTime)

    public static let utcTime = ASN1Identifier(ISO.`8824`.`1`.Identifier.utcTime)
}

extension ASN1Identifier: Hashable {}

extension ASN1Identifier: Sendable {}

extension ASN1Identifier: CustomStringConvertible {
    public var description: String {
        "ASN1Identifier(tagNumber: \(self.tagNumber), tagClass: \(self.tagClass))"
    }
}

extension Array where Element == UInt8 {
    mutating func writeIdentifier(_ identifier: ASN1Identifier, constructed: Bool) {
        var serializer = DER.Serializer()
        if constructed {
            serializer.appendConstructedNode(identifier: identifier) { _ in }
        } else {
            serializer.appendPrimitiveNode(identifier: identifier) { _ in }
        }
        self.append(contentsOf: serializer.serializedBytes.dropLast())
    }
}
