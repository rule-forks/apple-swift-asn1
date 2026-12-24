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

extension ASN1NodeCollection {
    public struct Iterator: IteratorProtocol, Sendable {
        var base: ISO.`8825`.`1`.Node.Collection.Iterator

        init(_ base: ISO.`8825`.`1`.Node.Collection.Iterator) {
            self.base = base
        }

        public mutating func next() -> ASN1Node? {
            self.base.next().map(ASN1Node.init)
        }
    }
}
