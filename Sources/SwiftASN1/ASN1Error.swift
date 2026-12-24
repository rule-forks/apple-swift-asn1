// ===----------------------------------------------------------------------===//
//
// This source file is part of the SwiftASN1 open source project
//
// Copyright (c) 2020 Apple Inc. and the SwiftASN1 project authors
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

public struct ASN1Error: Swift.Error, Hashable, CustomStringConvertible {

    private let backing: Backing

    private init(backing: Backing) {
        self.backing = backing
    }

    init(_ error: ISO.`8824`.`1`.Error) {
        self.backing = .asn1(error)
    }
}

extension ASN1Error {
    public struct ErrorCode: Hashable, Sendable, CustomStringConvertible {
        fileprivate enum BackingCode: Hashable {
            case asn1(ISO.`8824`.`1`.Error.Code)
            case invalidPEMDocument
        }

        fileprivate var backingCode: BackingCode

        fileprivate init(_ backingCode: BackingCode) {
            self.backingCode = backingCode
        }

        public static let unexpectedFieldType = ErrorCode(.asn1(.unexpectedFieldType))

        public static let invalidASN1Object = ErrorCode(.asn1(.invalidASN1Object))

        public static let invalidASN1IntegerEncoding = ErrorCode(.asn1(.invalidASN1IntegerEncoding))

        public static let truncatedASN1Field = ErrorCode(.asn1(.truncatedASN1Field))

        public static let unsupportedFieldLength = ErrorCode(.asn1(.unsupportedFieldLength))

        public static let invalidPEMDocument = ErrorCode(.invalidPEMDocument)

        public static let invalidStringRepresentation = ErrorCode(.asn1(.invalidStringRepresentation))

        public static let tooFewOIDComponents = ErrorCode(.asn1(.tooFewOIDComponents))

        public var description: String {
            switch self.backingCode {
            case .asn1(let code): code.description
            case .invalidPEMDocument: "invalidPEMDocument"
            }
        }
    }
}

extension ASN1Error {
    private enum Backing: Hashable {
        case asn1(ISO.`8824`.`1`.Error)
        case pem(reason: String, file: String, line: UInt)

        static func == (lhs: Self, rhs: Self) -> Bool {
            lhs.code == rhs.code
        }

        func hash(into hasher: inout Hasher) {
            hasher.combine(self.code)
        }

        var code: ErrorCode {
            switch self {
            case .asn1(let error): ErrorCode(.asn1(error.code))
            case .pem: .invalidPEMDocument
            }
        }
    }

    public var code: ErrorCode {
        self.backing.code
    }

    public var description: String {
        switch self.backing {
        case .asn1(let error):
            let text = error.description.dropFirst("ISO.8824.Error.".count)
            guard error.code == .unexpectedFieldType else { return "ASN1Error.\(text)" }
            return "ASN1Error.\(self.code): ASN1" + text.dropFirst("unexpectedFieldType: ISO.8824.".count)

        case .pem(let reason, let file, let line):
            return "ASN1Error.\(self.code): \(reason) \(file):\(line)"
        }
    }

    @inline(never)
    public static func unexpectedFieldType(
        _ identifier: ASN1Identifier,
        file: String = #fileID,
        line: UInt = #line
    ) -> ASN1Error {
        ASN1Error(.unexpectedFieldType(identifier.base, file: file, line: line))
    }

    @inline(never)
    public static func invalidASN1Object(
        reason: String,
        file: String = #fileID,
        line: UInt = #line
    ) -> ASN1Error {
        ASN1Error(.invalidASN1Object(reason: reason, file: file, line: line))
    }

    @inline(never)
    public static func invalidASN1IntegerEncoding(
        reason: String,
        file: String = #fileID,
        line: UInt = #line
    ) -> ASN1Error {
        ASN1Error(.invalidASN1IntegerEncoding(reason: reason, file: file, line: line))
    }

    @inline(never)
    public static func truncatedASN1Field(
        file: String = #fileID,
        line: UInt = #line
    ) -> ASN1Error {
        ASN1Error(.truncatedASN1Field(file: file, line: line))
    }

    @inline(never)
    public static func unsupportedFieldLength(
        reason: String,
        file: String = #fileID,
        line: UInt = #line
    ) -> ASN1Error {
        ASN1Error(.unsupportedFieldLength(reason: reason, file: file, line: line))
    }

    @inline(never)
    public static func invalidPEMDocument(
        reason: String,
        file: String = #fileID,
        line: UInt = #line
    ) -> ASN1Error {
        ASN1Error(backing: .pem(reason: reason, file: file, line: line))
    }

    @inline(never)
    public static func invalidStringRepresentation(
        reason: String,
        file: String = #fileID,
        line: UInt = #line
    ) -> ASN1Error {
        ASN1Error(.invalidStringRepresentation(reason: reason, file: file, line: line))
    }

    @inline(never)
    public static func tooFewOIDComponents(
        reason: String,
        file: String = #fileID,
        line: UInt = #line
    ) -> ASN1Error {
        ASN1Error(.tooFewOIDComponents(reason: reason, file: file, line: line))
    }
}
