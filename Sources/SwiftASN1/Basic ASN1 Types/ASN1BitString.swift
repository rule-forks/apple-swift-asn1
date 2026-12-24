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

public struct ASN1BitString: DERImplicitlyTaggable, BERImplicitlyTaggable {

    public var bytes: ArraySlice<UInt8> {
        didSet {
            ASN1Error.trapping { try validate() }
        }
    }

    public var paddingBits: Int {
        didSet {
            ASN1Error.trapping { try validate() }
        }
    }

    public init(derEncoded node: ASN1Node, withIdentifier identifier: ASN1Identifier) throws {
        let base = try ISO.`8824`.`1`.BitString(reading: node, as: identifier)
        self.bytes = base.bytes
        self.paddingBits = Int(clamping: base.paddingBits)
    }

    public init(berEncoded node: ASN1Node, withIdentifier identifier: ASN1Identifier) throws {
        self = try Self(derEncoded: node, withIdentifier: identifier)
    }

    public init(bytes: ArraySlice<UInt8>, paddingBits: Int = 0) {
        self.bytes = bytes
        self.paddingBits = paddingBits
        ASN1Error.trapping { try validate() }
    }
}

extension ASN1BitString: Hashable {}

extension ASN1BitString: Sendable {}

extension ASN1BitString {
    @safe
    public func withUnsafeBytes<R>(_ body: (UnsafeRawBufferPointer) throws -> R) rethrows -> R {
        try self.bytes.withUnsafeBytes(body)
    }
}

extension ASN1BitString {
    public static var defaultIdentifier: ASN1Identifier {
        .bitString
    }

    public func serialize(into coder: inout DER.Serializer, withIdentifier identifier: ASN1Identifier) throws {
        try self.base().write(into: &coder, as: identifier)
    }

    private func base() throws -> ISO.`8824`.`1`.BitString {
        try ASN1Error.converting { () throws(ISO.`8824`.`1`.Error) in
            guard let paddingBits = UInt(exactly: self.paddingBits) else {
                throw .invalidASN1Object(reason: "Invalid number of padding bits: \(self.paddingBits)")
            }
            return try ISO.`8824`.`1`.BitString(bytes: self.bytes, paddingBits: Cardinal(paddingBits))
        }
    }

    private func validate() throws {
        _ = try self.base()
    }
}
