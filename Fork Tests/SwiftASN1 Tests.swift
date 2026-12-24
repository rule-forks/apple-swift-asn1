import SwiftASN1
import Testing

@Suite
struct `SwiftASN1 Tests` {
    struct Refusal: Swift.Error, Equatable {}

    static let sequence: [UInt8] = [0x30, 0x03, 0x02, 0x01, 0x05]

    static func pem(_ body: String) -> String {
        "-----BEGIN X-----\n\(body)\n-----END X-----"
    }

    static func number<Number: ASN1IntegerRepresentable & Equatable>(_ value: Number, _ bytes: [UInt8]) throws {
        var serializer = DER.Serializer()
        try serializer.serialize(value)
        #expect(serializer.serializedBytes == bytes)
        #expect(try Number(derEncoded: bytes) == value)
        #expect(try Number(berEncoded: bytes) == value)
    }
}

extension `SwiftASN1 Tests` {
    @Test
    func `numbers around each octet boundary are written and read back`() throws {
        try Self.number(0, [2, 1, 0])
        try Self.number(127, [2, 1, 0x7F])
        try Self.number(128, [2, 2, 0, 0x80])
        try Self.number(-128, [2, 1, 0x80])
        try Self.number(-129, [2, 2, 0xFF, 0x7F])
        try Self.number(Int8.min, [2, 1, 0x80])
        try Self.number(UInt8.max, [2, 2, 0, 0xFF])
        try Self.number(UInt64.max, [2, 9, 0] + Array(repeating: 0xFF, count: 8))
        try Self.number(Int64.min, [2, 8, 0x80] + Array(repeating: 0, count: 7))
        try Self.number([0x80, 1] as ArraySlice<UInt8>, [2, 3, 0, 0x80, 1])
    }

    @Test
    func `the bytes of a positive signed number hold its sign`() {
        #expect(Int(128).withBigEndianIntegerBytes { Array($0) } == [0, 0x80])
        #expect(UInt(128).withBigEndianIntegerBytes { Array($0) } == [0x80])
        #expect(Int8(-1).withBigEndianIntegerBytes { Array($0) } == [0xFF])
        #expect(Array(IntegerBytesCollection(0x0102)) == [1, 2])
        #expect(IntegerBytesCollection(0).isEmpty)
    }

    @Test
    func `a number that is too long, empty or not minimal is refused`() {
        #expect(throws: ASN1Error.invalidASN1Object(reason: "")) { try Int8(derEncoded: [2, 2, 1, 0]) }
        for bytes in [[2, 0], [2, 2, 0, 1], [2, 2, 0xFF, 0x80]] as [[UInt8]] {
            #expect(throws: ASN1Error.invalidASN1IntegerEncoding(reason: "")) { try Int(derEncoded: bytes) }
        }
        #expect(throws: ASN1Error.invalidASN1IntegerEncoding(reason: "")) { try UInt(derEncoded: [2, 1, 0x80]) }
    }
}

extension `SwiftASN1 Tests` {
    @Test
    func `an error of a builder reaches the caller as it was thrown`() throws {
        let node = try DER.parse(Self.sequence)
        #expect(throws: Refusal()) { try DER.sequence(node, identifier: .sequence) { _ in throw Refusal() } }
        #expect(throws: Refusal()) {
            var serializer = DER.Serializer()
            try serializer.appendConstructedNode(identifier: .sequence) { _ in throw Refusal() }
        }
        #expect(throws: ASN1Error.unexpectedFieldType(.sequence)) {
            try DER.sequence(node, identifier: .set) { _ in throw Refusal() }
        }
        #expect(throws: ASN1Error.invalidASN1Object(reason: "")) { try DER.sequence(node, identifier: .sequence) { _ in } }
    }

    @Test
    func `an error names its code and its reason`() {
        let refused = ASN1Error.invalidASN1Object(reason: "why", file: "F", line: 7)
        #expect(refused.description == "ASN1Error.invalidASN1Object: why F:7")
        let field = ASN1Error.unexpectedFieldType(.integer, file: "F", line: 7)
        #expect(field.description == "ASN1Error.unexpectedFieldType: ASN1Identifier(tagNumber: 2, tagClass: universal) F:7")
        #expect(ASN1Error.invalidPEMDocument(reason: "why", file: "F", line: 7).description == "ASN1Error.invalidPEMDocument: why F:7")
        #expect(refused == .invalidASN1Object(reason: "another"))
        #expect(refused != .truncatedASN1Field())
    }

    @Test
    func `a node keeps what is set on it`() throws {
        var node = try DER.parse(Self.sequence)
        node.identifier = .set
        node.identifier.tagClass = .private
        node.content = .primitive([9])
        node.encodedBytes = [1]
        #expect(node.identifier == ASN1Identifier(tagWithNumber: 17, tagClass: .private))
        #expect(node.content == .primitive([9]))
        #expect(node.encodedBytes == [1])
    }
}

extension `SwiftASN1 Tests` {
    @Test
    func `a SET takes its fields in any order, and a SET OF does not`() throws {
        let node = try DER.parse([0x31, 6, 4, 1, 1, 2, 1, 5])
        let number = try DER.set(node, identifier: .set) { nodes in
            _ = try ASN1OctetString(derEncoded: &nodes)
            return try Int(derEncoded: &nodes)
        }
        #expect(number == 5)
        let unordered = try DER.parse([0x31, 6, 2, 1, 5, 2, 1, 4])
        #expect(throws: ASN1Error.invalidASN1Object(reason: "")) { try DER.set(of: Int.self, identifier: .set, rootNode: unordered) }
        #expect(try BER.set(of: Int.self, identifier: .set, rootNode: unordered) == [5, 4])
    }

    @Test
    func `each member of a lazy set is read on its own`() throws {
        let node = try DER.parse([0x31, 6, 1, 1, 0xFF, 2, 1, 5])
        let read = try DER.lazySet(of: Int.self, identifier: .set, rootNode: node).map { try? $0.get() }
        #expect(read == [nil, 5])
    }

    @Test
    func `the elements of a SET OF are written in order`() throws {
        var serializer = DER.Serializer()
        try serializer.serializeSetOf([300, 5, 4])
        #expect(serializer.serializedBytes == [0x31, 10, 2, 1, 4, 2, 1, 5, 2, 2, 1, 0x2C])
    }

    @Test
    func `the constructed encoding of a bit string is refused in BER, and that of an octet string is read`() throws {
        #expect(throws: ASN1Error.invalidASN1Object(reason: "")) { try ASN1BitString(berEncoded: [0x23, 4, 3, 2, 0, 1]) }
        #expect(try ASN1OctetString(berEncoded: [0x24, 6, 4, 1, 1, 4, 1, 2]).bytes == [1, 2])
    }

    @Test
    func `nested values with long lengths are written and read back`() throws {
        var serializer = DER.Serializer()
        let bytes = ASN1OctetString(contentBytes: ArraySlice(repeating: 7, count: 300))
        try serializer.appendConstructedNode(identifier: .sequence) { outer in
            try outer.serialize(explicitlyTaggedWithTagNumber: 40, tagClass: .contextSpecific) { try $0.serialize(bytes) }
            try outer.serialize(1)
        }
        let node = try DER.parse(serializer.serializedBytes)
        let read = try DER.sequence(node, identifier: .sequence) { nodes in
            let read = try DER.explicitlyTagged(&nodes, tagNumber: 40, tagClass: .contextSpecific) { try ASN1OctetString(derEncoded: $0) }
            #expect(try Int(derEncoded: &nodes) == 1)
            return read
        }
        #expect(read == bytes)
        #expect(try ASN1Any(erasing: bytes) == ASN1Any(derEncoded: DER.parse(ASN1OctetString.encoded(bytes))))
    }
}

extension ASN1OctetString {
    fileprivate static func encoded(_ value: Self) throws -> [UInt8] {
        var serializer = DER.Serializer()
        try serializer.serialize(value)
        return serializer.serializedBytes
    }
}

extension `SwiftASN1 Tests` {
    @Test
    func `an object identifier takes and gives its first two components as Apple's does`() throws {
        #expect(ASN1ObjectIdentifier.NameAttributes.commonName.oidComponents == [2, 5, 4, 3])
        #expect(try ASN1ObjectIdentifier(dotRepresentation: "2.100.3").oidComponents == [4, 20, 3])
        #expect(try ASN1ObjectIdentifier(elements: [1, 50]).oidComponents == [2, 10])
        #expect(try ASN1ObjectIdentifier(elements: [0, 0]).description == "0.0")
        #expect(throws: ASN1Error.tooFewOIDComponents(reason: "")) { try ASN1ObjectIdentifier(elements: [1]) }
        #expect(throws: ASN1Error.invalidStringRepresentation(reason: "")) { try ASN1ObjectIdentifier(dotRepresentation: "1..2") }
    }

    @Test
    func `strings keep the bytes that Apple's keep`() throws {
        #expect(ASN1UTF8String(contentBytes: [0xFF]).bytes == [0xFF])
        #expect(try ASN1UTF8String(derEncoded: [12, 1, 0xFF]).bytes == [0xFF])
        #expect(ASN1UniversalString(stringLiteral: "aé").bytes == [0x61, 0xC3, 0xA9])
        #expect(ASN1BMPString(stringLiteral: "aé").bytes == [0, 0x61, 0, 0xE9])
        #expect(throws: ASN1Error.invalidStringRepresentation(reason: "")) { try ASN1PrintableString(contentBytes: [0x2A]) }
        #expect(ASN1IA5String(stringLiteral: "ab").withUnsafeBytes { unsafe Array($0) } == [0x61, 0x62])
    }

    @Test
    func `the fields of a time are set one by one`() throws {
        var time = try GeneralizedTime(year: 2024, month: 2, day: 29, hours: 1, minutes: 2, seconds: 3, fractionalSeconds: 0.5)
        time.hours = 23
        time.rawFractionalSeconds = [0x32, 0x35]
        #expect(time.fractionalSeconds == 0.25)
        time.fractionalSeconds = 0.75
        #expect(time.rawFractionalSeconds == [0x37, 0x35])
        #expect(time.day == 29)
        #expect(throws: ASN1Error.invalidASN1Object(reason: "")) {
            try UTCTime(year: 2050, month: 1, day: 1, hours: 0, minutes: 0, seconds: 0)
        }
    }

    @Test(arguments: ["1e-5", "e", " 5", "+5", ".5", "50"])
    func `a fraction of a second that is no row of digits, or ends in a zero, is refused`(fraction: String) {
        #expect(throws: ASN1Error.invalidASN1Object(reason: "")) {
            try GeneralizedTime(
                year: 2024,
                month: 2,
                day: 29,
                hours: 1,
                minutes: 2,
                seconds: 3,
                rawFractionalSeconds: ArraySlice(fraction.utf8)
            )
        }
    }
}

extension `SwiftASN1 Tests` {
    @Test(arguments: ["AQ==", "AR==", "AQI=", "AQID", "AQID\r"])
    func `a PEM body is read`(body: String) throws {
        #expect(try PEMDocument(pemString: Self.pem(body)).derBytes.first == 1)
    }

    @Test(arguments: ["", "AQ", "AQ=", "A", "AQ ==", "AQ==\n", "AQ=A", "AQ==AQ==", "é", "\n", "====", "AQI=\nAQI=", "AQID=", "AQI=="])
    func `a PEM body that is no strict base64 is refused`(body: String) {
        #expect(throws: ASN1Error.invalidPEMDocument(reason: "")) { try PEMDocument(pemString: Self.pem(body)) }
    }

    @Test
    func `a PEM document is written in lines of 64 characters, with any discriminator`() throws {
        let document = PEMDocument(type: "naïve - x", derBytes: Array(repeating: 0, count: 49))
        let line = String(repeating: "A", count: 64)
        #expect(document.pemString == "-----BEGIN naïve - x-----\n\(line)\nAA==\n-----END naïve - x-----")
        #expect(try PEMDocument.parseMultiple(pemString: "before\n\(document.pemString) \(document.pemString)") == [document, document])
    }
}
