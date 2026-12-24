// ===----------------------------------------------------------------------===//
//
// This source file is part of the SwiftASN1 open source project
//
// Copyright (c) 2021 Apple Inc. and the SwiftASN1 project authors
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

public struct GeneralizedTime: DERImplicitlyTaggable, BERImplicitlyTaggable, Hashable, Sendable {
    private var base: ISO.`8824`.`1`.GeneralizedTime

    public init(
        year: Int,
        month: Int,
        day: Int,
        hours: Int,
        minutes: Int,
        seconds: Int,
        fractionalSeconds: Double
    ) throws {
        self.base = try ASN1Error.converting { () throws(ISO.`8824`.`1`.Error) in
            try ISO.`8824`.`1`.GeneralizedTime(
                year: year,
                month: month,
                day: day,
                hours: hours,
                minutes: minutes,
                seconds: seconds,
                fractionalSeconds: fractionalSeconds
            )
        }
    }

    public init(
        year: Int,
        month: Int,
        day: Int,
        hours: Int,
        minutes: Int,
        seconds: Int,
        rawFractionalSeconds: ArraySlice<UInt8>
    ) throws {
        self.base = try ASN1Error.converting { () throws(ISO.`8824`.`1`.Error) in
            try ISO.`8824`.`1`.GeneralizedTime(
                year: year,
                month: month,
                day: day,
                hours: hours,
                minutes: minutes,
                seconds: seconds,
                rawFractionalSeconds: rawFractionalSeconds
            )
        }
    }

    public init(derEncoded node: ASN1Node, withIdentifier identifier: ASN1Identifier) throws {
        self.base = try .init(reading: node, as: identifier)
    }

    public init(berEncoded node: ASN1Node, withIdentifier identifier: ASN1Identifier) throws {
        self.base = try .init(readingBER: node, as: identifier)
    }
}

extension GeneralizedTime: Comparable {
    public static func < (lhs: GeneralizedTime, rhs: GeneralizedTime) -> Bool {
        lhs.base < rhs.base
    }
}

extension GeneralizedTime {

    public static var defaultIdentifier: ASN1Identifier {
        .generalizedTime
    }

    public var year: Int {
        get { self.base.year }
        set { self = ASN1Error.trapping { try self.replacing(year: newValue) } }
    }

    public var month: Int {
        get { self.base.month }
        set { self = ASN1Error.trapping { try self.replacing(month: newValue) } }
    }

    public var day: Int {
        get { self.base.day }
        set { self = ASN1Error.trapping { try self.replacing(day: newValue) } }
    }

    public var hours: Int {
        get { self.base.hours }
        set { self = ASN1Error.trapping { try self.replacing(hours: newValue) } }
    }

    public var minutes: Int {
        get { self.base.minutes }
        set { self = ASN1Error.trapping { try self.replacing(minutes: newValue) } }
    }

    public var seconds: Int {
        get { self.base.seconds }
        set { self = ASN1Error.trapping { try self.replacing(seconds: newValue) } }
    }

    public var fractionalSeconds: Double {
        get { self.base.fractionalSeconds }
        set {
            self = ASN1Error.trapping {
                try GeneralizedTime(
                    year: self.year,
                    month: self.month,
                    day: self.day,
                    hours: self.hours,
                    minutes: self.minutes,
                    seconds: self.seconds,
                    fractionalSeconds: newValue
                )
            }
        }
    }

    public var rawFractionalSeconds: ArraySlice<UInt8> {
        get { self.base.rawFractionalSeconds }
        set { self = ASN1Error.trapping { try self.replacing(rawFractionalSeconds: newValue) } }
    }

    public func serialize(into coder: inout DER.Serializer, withIdentifier identifier: ASN1Identifier) throws {
        try self.base.write(into: &coder, as: identifier)
    }

    private func replacing(
        year: Int? = nil,
        month: Int? = nil,
        day: Int? = nil,
        hours: Int? = nil,
        minutes: Int? = nil,
        seconds: Int? = nil,
        rawFractionalSeconds: ArraySlice<UInt8>? = nil
    ) throws -> Self {
        try Self(
            year: year ?? self.year,
            month: month ?? self.month,
            day: day ?? self.day,
            hours: hours ?? self.hours,
            minutes: minutes ?? self.minutes,
            seconds: seconds ?? self.seconds,
            rawFractionalSeconds: rawFractionalSeconds ?? self.rawFractionalSeconds
        )
    }
}
