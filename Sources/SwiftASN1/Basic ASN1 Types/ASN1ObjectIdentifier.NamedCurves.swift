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

@available(*, unavailable)
extension ASN1ObjectIdentifier.NamedCurves: Sendable {}

extension ASN1ObjectIdentifier {
    public enum NamedCurves {
        public static let secp256r1: ASN1ObjectIdentifier = [1, 2, 840, 10_045, 3, 1, 7]

        public static let secp384r1: ASN1ObjectIdentifier = [1, 3, 132, 0, 34]

        public static let secp521r1: ASN1ObjectIdentifier = [1, 3, 132, 0, 35]
    }
}
