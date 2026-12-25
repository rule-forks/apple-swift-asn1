import SwiftASN1

enum Reading {
    static func tag(_ identifier: ASN1Identifier) -> String {
        "\(identifier.tagClass) \(identifier.tagNumber)"
    }

    static func shown(_ node: ASN1Node, _ budget: inout Int) -> String {
        budget -= 1
        var text = "(\(tag(node.identifier)) \(hex(node.encodedBytes.prefix(400))) \(node.encodedBytes.count) "
        switch node.content {
        case .primitive(let bytes): text += "primitive \(hex(bytes.prefix(400)))"
        case .constructed(let nodes):
            for child in nodes where budget > 0 { text += shown(child, &budget) }
        }
        return text + ")"
    }

    static func written(_ node: ASN1Node) -> String {
        var serializer = DER.Serializer()
        serializer.serialize(node)
        return hex(serializer.serializedBytes)
    }

    static func tree(_ node: ASN1Node) throws -> String {
        var budget = 100
        var text = shown(node, &budget) + "\nwritten \(written(node))"
        var changed = node
        changed.identifier = ASN1Identifier(tagWithNumber: 9, tagClass: .application)
        text += "\nwritten with another tag \(written(changed))"
        text += "\nequal \(node == node) \(node == changed)"
        return text
    }

    static func nodes(_ root: ASN1Node) -> [ASN1Node] {
        var found = [root]
        var next = 0
        while next < found.count, found.count < 24 {
            if case .constructed(let children) = found[next].content {
                for child in children where found.count < 24 { found.append(child) }
            }
            next += 1
        }
        return found
    }

    static func value<Value: DERImplicitlyTaggable & BERImplicitlyTaggable>(
        _ type: Value.Type,
        _ node: ASN1Node,
        ber: Bool,
        _ show: (Value) -> String
    ) -> String {
        do {
            let value = try ber
                ? Value(berEncoded: node, withIdentifier: node.identifier)
                : Value(derEncoded: node, withIdentifier: node.identifier)
            var text = "\(Value.self) \(show(value))"
            do {
                var serializer = DER.Serializer()
                try value.serialize(into: &serializer, withIdentifier: node.identifier)
                text += " written \(hex(serializer.serializedBytes))"
            } catch {
                text += " not written \(code(error))"
            }
            return text + "\n"
        } catch {
            return "\(Value.self) \(code(error))\n"
        }
    }

    static func values(_ root: ASN1Node, ber: Bool) throws -> String {
        var text = ""
        var times: [GeneralizedTime] = []
        for node in nodes(root) {
            text += "node \(tag(node.identifier))\n"
            text += value(Bool.self, node, ber: ber) { "\($0)" }
            text += value(Int.self, node, ber: ber) { "\($0)" }
            text += value(Int8.self, node, ber: ber) { "\($0)" }
            text += value(Int16.self, node, ber: ber) { "\($0)" }
            text += value(Int32.self, node, ber: ber) { "\($0)" }
            text += value(Int64.self, node, ber: ber) { "\($0)" }
            text += value(UInt.self, node, ber: ber) { "\($0)" }
            text += value(UInt8.self, node, ber: ber) { "\($0)" }
            text += value(UInt16.self, node, ber: ber) { "\($0)" }
            text += value(UInt32.self, node, ber: ber) { "\($0)" }
            text += value(UInt64.self, node, ber: ber) { "\($0)" }
            text += value(ArraySlice<UInt8>.self, node, ber: ber) { hex($0) }
            text += value(ASN1Null.self, node, ber: ber) { _ in "" }
            text += value(ASN1ObjectIdentifier.self, node, ber: ber) { "\($0) \($0.oidComponents)" }
            text += value(ASN1BitString.self, node, ber: ber) { "\($0.paddingBits) \(hex($0.bytes))" }
            text += value(ASN1OctetString.self, node, ber: ber) { hex($0.bytes) }
            text += value(ASN1UTF8String.self, node, ber: ber) { "\(hex($0.bytes)) \(String($0).debugDescription)" }
            text += value(ASN1PrintableString.self, node, ber: ber) { "\(hex($0.bytes)) \(String($0).debugDescription)" }
            text += value(ASN1VisibleString.self, node, ber: ber) { hex($0.bytes) }
            text += value(ASN1IA5String.self, node, ber: ber) { hex($0.bytes) }
            text += value(ASN1TeletexString.self, node, ber: ber) { hex($0.bytes) }
            text += value(ASN1BMPString.self, node, ber: ber) { hex($0.bytes) }
            text += value(ASN1UniversalString.self, node, ber: ber) { hex($0.bytes) }
            text += value(UTCTime.self, node, ber: ber) {
                "\($0.year) \($0.month) \($0.day) \($0.hours) \($0.minutes) \($0.seconds)"
            }
            text += value(GeneralizedTime.self, node, ber: ber) {
                "\($0.year) \($0.month) \($0.day) \($0.hours) \($0.minutes) \($0.seconds) "
                    + "\($0.fractionalSeconds) \(hex($0.rawFractionalSeconds))"
            }
            if let time = try? GeneralizedTime(derEncoded: node, withIdentifier: node.identifier) { times.append(time) }
            let any = ber ? ASN1Any(berEncoded: node) : ASN1Any(derEncoded: node)
            text += "any \(any.description.prefix(200))\n"
            if let number = try? Int(asn1Any: any) { text += "any as a number \(number)\n" }
        }
        for (first, second) in zip(times, times.dropFirst()) {
            text += "times \(first < second) \(first == second)\n"
        }
        return text
    }

    static func outcome<Value>(_ body: () throws -> Value) -> String {
        do {
            return "\(try body())\n"
        } catch {
            return "\(code(error))\n"
        }
    }

    static func distinguished(_ root: ASN1Node, _ input: Input) throws -> String {
        let choice = UInt(input.choice)
        var text = ""
        for node in nodes(root).prefix(8) {
            text += outcome { try DER.sequence(of: Int.self, identifier: .sequence, rootNode: node) }
            text += outcome { try DER.set(of: Int.self, identifier: .set, rootNode: node) }
            text += outcome { try DER.set(of: ASN1OctetString.self, identifier: .set, rootNode: node).map { hex($0.bytes) } }
            text += outcome {
                try DER.lazySet(of: Int.self, identifier: .set, rootNode: node).map { result in
                    outcome { try result.get() }
                }
            }
            text += outcome { try DER.explicitlyTagged(node, tagNumber: choice, tagClass: .contextSpecific) { written($0) } }
            text += outcome {
                try DER.sequence(node, identifier: node.identifier) { nodes in
                    var read = outcome {
                        try DER.optionalExplicitlyTagged(&nodes, tagNumber: choice, tagClass: .contextSpecific) { written($0) }
                    }
                    read += outcome { try DER.optionalImplicitlyTagged(&nodes) as Int? }
                    read += outcome {
                        try DER.optionalImplicitlyTagged(&nodes, tagNumber: choice, tagClass: .contextSpecific) { written($0) }
                    }
                    read += outcome { try DER.decodeDefault(&nodes, defaultValue: false) }
                    read += outcome { try DER.decodeDefault(&nodes, identifier: .integer, defaultValue: 1) }
                    read += outcome {
                        try DER.decodeDefaultExplicitlyTagged(
                            &nodes,
                            tagNumber: choice,
                            tagClass: .contextSpecific,
                            defaultValue: 0
                        ) as Int
                    }
                    read += outcome { try Int(derEncoded: &nodes) }
                    if choice > 1 {
                        read += outcome {
                            try DER.explicitlyTagged(&nodes, tagNumber: choice, tagClass: .contextSpecific) { written($0) }
                        }
                        read += outcome { try DER.sequence(of: Int.self, identifier: .sequence, nodes: &nodes) }
                        read += outcome { try DER.set(of: Int.self, identifier: .set, nodes: &nodes) }
                    }
                    while let rest = nodes.next() { read += written(rest) }
                    return read
                }
            }
        }
        return text
    }

    static func basic(_ root: ASN1Node, _ input: Input) throws -> String {
        let choice = UInt(input.choice)
        var text = ""
        for node in nodes(root).prefix(8) {
            text += outcome { try BER.sequence(of: Int.self, identifier: .sequence, rootNode: node) }
            text += outcome { try BER.set(of: Int.self, identifier: .set, rootNode: node) }
            text += outcome {
                try BER.lazySet(of: Int.self, identifier: .set, rootNode: node).map { result in
                    outcome { try result.get() }
                }
            }
            text += outcome { try BER.explicitlyTagged(node, tagNumber: choice, tagClass: .contextSpecific) { written($0) } }
            text += outcome {
                try BER.sequence(node, identifier: node.identifier) { nodes in
                    var read = outcome {
                        try BER.optionalExplicitlyTagged(&nodes, tagNumber: choice, tagClass: .contextSpecific) { written($0) }
                    }
                    read += outcome { try BER.optionalImplicitlyTagged(&nodes) as Int? }
                    read += outcome { try BER.decodeDefault(&nodes, defaultValue: false) }
                    read += outcome {
                        try BER.decodeDefaultExplicitlyTagged(
                            &nodes,
                            tagNumber: choice,
                            tagClass: .contextSpecific,
                            defaultValue: 0
                        ) as Int
                    }
                    read += outcome { try Int(berEncoded: &nodes) }
                    while let rest = nodes.next() { read += written(rest) }
                    return read
                }
            }
        }
        return text
    }

    static func shown(_ document: PEMDocument) -> String {
        "\(document.discriminator.debugDescription) \(hex(document.derBytes)) \(document.pemString.debugDescription)"
    }

    static func document(_ pem: String) throws -> String {
        try coded { shown(try PEMDocument(pemString: pem)) }
    }

    static func documents(_ pem: String) throws -> String {
        try coded { try PEMDocument.parseMultiple(pemString: pem).map(shown).joined(separator: "\n") }
    }
}
