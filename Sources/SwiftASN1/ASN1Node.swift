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

public struct ASN1Node: Hashable, Sendable {
    var base: ISO.`8825`.`1`.Node

    init(_ base: ISO.`8825`.`1`.Node) {
        self.base = base
    }
}

extension ASN1Node {

    public var identifier: ASN1Identifier {
        get { ASN1Identifier(self.base.identifier) }
        set { self.base.identifier = newValue.base }
    }

    public var content: Content {
        get {
            switch self.base.content {
            case .constructed(let nodes): .constructed(ASN1NodeCollection(nodes))
            case .primitive(let bytes): .primitive(bytes)
            }
        }
        set {
            self.base.content =
                switch newValue {
                case .constructed(let nodes): .constructed(nodes.base)
                case .primitive(let bytes): .primitive(bytes)
                }
        }
    }

    public var encodedBytes: ArraySlice<UInt8> {
        get { self.base.encodedBytes }
        set { self.base.encodedBytes = newValue }
    }
}
