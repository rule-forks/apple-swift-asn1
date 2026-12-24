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

extension ASN1 {
    public struct LazySetOfSequence<T>: Swift.Sequence {
        public typealias Element = Result<T, any Swift.Error>

        public struct Iterator: IteratorProtocol {
            var wrapped: ISO.`8825`.`1`.Members<UnreadNode>.Iterator

            let read: (ASN1Node) throws -> T

            public mutating func next() -> Element? {
                self.wrapped.next().map { element in
                    Result { try read(ASN1Node(element.get().node)) }
                }
            }
        }

        let wrapped: ISO.`8825`.`1`.Members<UnreadNode>

        let read: (ASN1Node) throws -> T

        public func makeIterator() -> Iterator {
            Iterator(wrapped: self.wrapped.makeIterator(), read: self.read)
        }
    }
}

@available(*, unavailable)
extension ASN1.LazySetOfSequence: Sendable {}

@available(*, unavailable)
extension ASN1.LazySetOfSequence.Iterator: Sendable {}
