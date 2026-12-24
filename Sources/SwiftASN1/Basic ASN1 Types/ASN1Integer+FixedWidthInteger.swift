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

// This file does not import iso-8824, whose own integer bytes would otherwise be taken for `IntegerBytes`.

extension Int8: ASN1IntegerRepresentable {}

extension UInt8: ASN1IntegerRepresentable {}

extension Int16: ASN1IntegerRepresentable {}

extension UInt16: ASN1IntegerRepresentable {}

extension Int32: ASN1IntegerRepresentable {}

extension UInt32: ASN1IntegerRepresentable {}

extension Int64: ASN1IntegerRepresentable {}

extension UInt64: ASN1IntegerRepresentable {}

extension Int: ASN1IntegerRepresentable {}

extension UInt: ASN1IntegerRepresentable {}
