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

public protocol ASN1IntegerRepresentable: DERImplicitlyTaggable, BERImplicitlyTaggable {
    associatedtype IntegerBytes: RandomAccessCollection where IntegerBytes.Element == UInt8

    static var isSigned: Bool { get }

    init(derIntegerBytes: ArraySlice<UInt8>) throws

    init(berIntegerBytes: ArraySlice<UInt8>) throws

    func withBigEndianIntegerBytes<ReturnType>(_ body: (IntegerBytes) throws -> ReturnType) rethrows -> ReturnType
}

extension ASN1IntegerRepresentable {
    public static var defaultIdentifier: ASN1Identifier {
        .integer
    }

    public init(derEncoded node: ASN1Node, withIdentifier identifier: ASN1Identifier) throws {
        self = try Self(
            derIntegerBytes: Self.isSigned
                ? SignedIntegerBytes(reading: node, as: identifier).bytes
                : ArraySlice<UInt8>(reading: node, as: identifier)
        )
    }

    public init(berEncoded node: ASN1Node, withIdentifier identifier: ASN1Identifier) throws {
        self = try Self(
            berIntegerBytes: Self.isSigned
                ? SignedIntegerBytes(readingBER: node, as: identifier).bytes
                : ArraySlice<UInt8>(readingBER: node, as: identifier)
        )
    }

    public func serialize(into coder: inout DER.Serializer, withIdentifier identifier: ASN1Identifier) throws {
        let bytes = self.withBigEndianIntegerBytes { ArraySlice($0) }
        if Self.isSigned {
            try SignedIntegerBytes(derIntegerBytes: bytes).write(into: &coder, as: identifier)
        } else {
            try bytes.write(into: &coder, as: identifier)
        }
    }
}

extension ASN1IntegerRepresentable where Self: FixedWidthInteger {
    public init(derIntegerBytes bytes: ArraySlice<UInt8>) throws {
        guard bytes.count <= Self.bitWidth / 8 else {
            throw ASN1Error.invalidASN1Object(reason: "Unable to treat \(bytes.count) bytes as a \(Self.self)")
        }

        let isNegative = Self.isSigned && (bytes.first ?? 0) >= 0x80
        self = bytes.reduce(isNegative ? ~0 : 0) { $0 << 8 | Self(truncatingIfNeeded: $1) }
    }

    public init(berIntegerBytes bytes: ArraySlice<UInt8>) throws {
        self = try .init(derIntegerBytes: bytes)
    }

    public func withBigEndianIntegerBytes<ReturnType>(
        _ body: (IntegerBytesCollection<Self>) throws -> ReturnType
    ) rethrows -> ReturnType {
        try body(IntegerBytesCollection(self))
    }
}

public struct IntegerBytesCollection<Integer: FixedWidthInteger> {
    private var integer: Integer

    public init(_ integer: Integer) {
        self.integer = integer
    }
}

extension IntegerBytesCollection: Hashable {}

extension IntegerBytesCollection: Sendable where Integer: Sendable {}

extension IntegerBytesCollection: RandomAccessCollection {
    public struct Index {
        fileprivate var byteNumber: Int
    }

    public var startIndex: Index {
        Index(byteNumber: self.count)
    }

    public var endIndex: Index {
        Index(byteNumber: 0)
    }

    public var count: Int {
        let neededBits = self.integer.bitWidth - self.integer.leadingZeroBitCount
        let needsSignByte = Integer.isSigned && self.integer > 0 && neededBits.isMultiple(of: 8)
        return (neededBits + 7) / 8 + (needsSignByte ? 1 : 0)
    }

    public subscript(index: Index) -> UInt8 {
        UInt8(truncatingIfNeeded: Integer.Magnitude(truncatingIfNeeded: self.integer) >> ((index.byteNumber - 1) * 8))
    }
}

extension IntegerBytesCollection.Index: Hashable {}

extension IntegerBytesCollection.Index: Sendable {}

extension IntegerBytesCollection.Index: Comparable {
    public static func < (lhs: Self, rhs: Self) -> Bool {
        lhs.byteNumber > rhs.byteNumber
    }

    public static func > (lhs: Self, rhs: Self) -> Bool {
        lhs.byteNumber < rhs.byteNumber
    }

    public static func <= (lhs: Self, rhs: Self) -> Bool {
        lhs.byteNumber >= rhs.byteNumber
    }

    public static func >= (lhs: Self, rhs: Self) -> Bool {
        lhs.byteNumber <= rhs.byteNumber
    }
}

extension IntegerBytesCollection.Index: Strideable {
    public func advanced(by n: Int) -> IntegerBytesCollection<Integer>.Index {
        IntegerBytesCollection.Index(byteNumber: self.byteNumber - n)
    }

    public func distance(to other: IntegerBytesCollection<Integer>.Index) -> Int {
        self.byteNumber - other.byteNumber
    }
}
