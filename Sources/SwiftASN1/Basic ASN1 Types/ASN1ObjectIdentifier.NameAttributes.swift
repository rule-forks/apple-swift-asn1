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

import ISO_8824
import ISO_8825

@available(*, unavailable)
extension ASN1ObjectIdentifier.NameAttributes: Sendable {}

extension ASN1ObjectIdentifier {

    public enum NameAttributes {
        public static let name = ASN1ObjectIdentifier(ISO.`8824`.ObjectIdentifier.NameAttributes.name)

        public static let surname = ASN1ObjectIdentifier(ISO.`8824`.ObjectIdentifier.NameAttributes.surname)

        public static let givenName = ASN1ObjectIdentifier(ISO.`8824`.ObjectIdentifier.NameAttributes.givenName)

        public static let initials = ASN1ObjectIdentifier(ISO.`8824`.ObjectIdentifier.NameAttributes.initials)

        public static let generationQualifier = ASN1ObjectIdentifier(ISO.`8824`.ObjectIdentifier.NameAttributes.generationQualifier)

        public static let commonName = ASN1ObjectIdentifier(ISO.`8824`.ObjectIdentifier.NameAttributes.commonName)

        public static let localityName = ASN1ObjectIdentifier(ISO.`8824`.ObjectIdentifier.NameAttributes.localityName)

        public static let stateOrProvinceName = ASN1ObjectIdentifier(ISO.`8824`.ObjectIdentifier.NameAttributes.stateOrProvinceName)

        public static let organizationName = ASN1ObjectIdentifier(ISO.`8824`.ObjectIdentifier.NameAttributes.organizationName)

        public static let organizationalUnitName = ASN1ObjectIdentifier(ISO.`8824`.ObjectIdentifier.NameAttributes.organizationalUnitName)

        public static let title = ASN1ObjectIdentifier(ISO.`8824`.ObjectIdentifier.NameAttributes.title)

        public static let dnQualifier = ASN1ObjectIdentifier(ISO.`8824`.ObjectIdentifier.NameAttributes.dnQualifier)

        public static let countryName = ASN1ObjectIdentifier(ISO.`8824`.ObjectIdentifier.NameAttributes.countryName)

        public static let serialNumber = ASN1ObjectIdentifier(ISO.`8824`.ObjectIdentifier.NameAttributes.serialNumber)

        public static let pseudonym = ASN1ObjectIdentifier(ISO.`8824`.ObjectIdentifier.NameAttributes.pseudonym)

        public static let domainComponent = ASN1ObjectIdentifier(ISO.`8824`.ObjectIdentifier.NameAttributes.domainComponent)

        public static let emailAddress = ASN1ObjectIdentifier(ISO.`8824`.ObjectIdentifier.NameAttributes.emailAddress)
    }
}
