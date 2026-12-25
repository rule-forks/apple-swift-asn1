import SwiftASN1

/// The arguments of the values that a program makes itself.
struct Fields {
    var date: [Int]
    var seconds: Double
    var fraction: [UInt8]
    var number: Int
    var unsigned: UInt
    var bytes: [UInt8]
    var padding: Int
    var components: [UInt]
    var dotted: String
    var word: String
    var tag: UInt

    init(_ random: inout Random) {
        date = [
            random.pick([0, 1, 49, 50, 1949, 1950, 2000, 2024, 2049, 2050, 9999, 10000, -1]),
            random.chance(85) ? random.number(1...12) : random.pick([0, 13]),
            random.chance(85) ? random.number(1...28) : random.pick([0, 29, 30, 31, 32]),
            random.chance(92) ? random.number(0...23) : 24,
            random.chance(92) ? random.number(0...59) : 60,
            random.chance(92) ? random.number(0...59) : random.pick([60, 61, 62]),
        ]
        seconds = random.pick([0, 0, 0.5, 0.25, 0.1, 0.000001, 1e-12, 0.999999999, 0.3333333333333333, 1, -0.5])
        if random.chance(80) {
            let count = random.number(0...5)
            fraction = (0..<count).map { _ in UInt8(48 + random.number(0...9)) }
        } else {
            let other: [String] = ["1e-5", "5.0", "-5", " 1", "+1", "1e5", "nan", "inf", "0x1", "a", "10", "1_0", "٣"]
            fraction = Array(random.pick(other).utf8)
        }
        number = random.pick([0, 1, -1, 127, 128, -128, -129, 255, 256, 32767, -32768, Int.max, Int.min, random.number(-100000...100000)])
        unsigned = random.pick([0, 1, 127, 128, 255, 256, 65535, UInt.max, UInt(random.number(0...1_000_000))])
        bytes = Content.bytes(&random, upTo: 8)
        padding = random.chance(99) ? random.number(0...7) : random.pick([8, -1])
        let arcs: [UInt] = [0, 1, 2, 3, 39, 40, 47, 100, 127, 128, 113_549, UInt.max - 80, UInt.max]
        let count = random.number(0...5)
        components = (0..<count).map { _ in random.pick(arcs) }
        if components.count > 1, random.chance(70) { components[0] = UInt(random.number(0...2)) }
        dotted = components.map { "\($0)" }.joined(separator: ".")
        if random.chance(10) { dotted += random.pick([".", "..1", "a", " ", ".-1", ".+2", ".007", ".18446744073709551616"]) }
        word = Text.word(&random)
        tag = random.pick([0, 1, 3, 30, 31, 127, 128, UInt.max])
    }
}

enum Writing {
    static func written(_ body: (inout DER.Serializer) throws -> Void) -> String {
        do {
            var serializer = DER.Serializer()
            try body(&serializer)
            return hex(serializer.serializedBytes) + "\n"
        } catch {
            return code(error) + "\n"
        }
    }

    static func made<Value: DERImplicitlyTaggable>(_ fields: Fields, _ make: () throws -> Value) -> String {
        do {
            let value = try make()
            let identifier = ASN1Identifier(tagWithNumber: fields.tag, tagClass: .private)
            var text = written { try $0.serialize(value) }
            text += written { try value.serialize(into: &$0, withIdentifier: identifier) }
            text += written { try $0.serialize(value, explicitlyTaggedWithTagNumber: fields.tag, tagClass: .contextSpecific) }
            text += written { try $0.serialize(try ASN1Any(erasing: value)) }
            text += written { try $0.serialize(try ASN1Any(erasing: value, withIdentifier: identifier)) }
            var serializer = DER.Serializer()
            if (try? serializer.serialize(value)) != nil {
                let bytes = serializer.serializedBytes
                text += written { try $0.serialize(try Value(derEncoded: bytes)) }
            }
            return text
        } catch {
            return code(error) + "\n"
        }
    }

    static func values(_ fields: Fields) -> String {
        let date = fields.date
        var text = made(fields) { fields.number }
        text += made(fields) { fields.unsigned }
        text += made(fields) { Int8(truncatingIfNeeded: fields.number) }
        text += made(fields) { UInt16(truncatingIfNeeded: fields.number) }
        text += made(fields) { Int32(truncatingIfNeeded: fields.number) }
        text += made(fields) { UInt64(truncatingIfNeeded: fields.number) }
        text += made(fields) { ArraySlice(fields.bytes) }
        text += made(fields) { fields.number > 0 }
        text += made(fields) { ASN1Null() }
        text += made(fields) { try ASN1ObjectIdentifier(elements: fields.components) }
        text += made(fields) { try ASN1ObjectIdentifier(dotRepresentation: fields.dotted) }
        if (0...7).contains(fields.padding), fields.padding == 0 || !fields.bytes.isEmpty {
            var bytes = fields.bytes
            if !bytes.isEmpty { bytes[bytes.count - 1] &= 0xFF << UInt8(fields.padding) }
            text += made(fields) { ASN1BitString(bytes: bytes[...], paddingBits: fields.padding) }
        }
        text += made(fields) { ASN1OctetString(contentBytes: fields.bytes[...]) }
        text += made(fields) { ASN1UTF8String(fields.word) }
        text += made(fields) { try ASN1PrintableString(fields.word) }
        text += made(fields) { try ASN1PrintableString(contentBytes: fields.bytes[...]) }
        text += made(fields) { try ASN1IA5String(fields.word) }
        text += made(fields) { try ASN1IA5String(contentBytes: fields.bytes[...]) }
        text += made(fields) { ASN1BMPString(contentBytes: fields.bytes[...]) }
        text += made(fields) { ASN1UniversalString(contentBytes: fields.bytes[...]) }
        text += made(fields) {
            try UTCTime(year: date[0], month: date[1], day: date[2], hours: date[3], minutes: date[4], seconds: date[5])
        }
        text += made(fields) {
            try GeneralizedTime(
                year: date[0],
                month: date[1],
                day: date[2],
                hours: date[3],
                minutes: date[4],
                seconds: date[5],
                fractionalSeconds: fields.seconds
            )
        }
        let numbers = [fields.number, Int(fields.tag % 1000), 0, -fields.padding, 300]
        text += written { try $0.serializeSetOf(numbers) }
        text += written { try $0.serializeSequenceOf(numbers) }
        let strings = fields.bytes.map { ASN1OctetString(contentBytes: fields.bytes.prefix(Int($0 % 4))) }
        text += written { try $0.serializeSetOf(strings) }
        text += written { try $0.serializeOptionalImplicitlyTagged(fields.number > 0 ? fields.number : nil) }
        text += written { try $0.serializeOptionalImplicitlyTagged(fields.padding, withIdentifier: .enumerated) }
        text += written { serializer in
            let identifier = ASN1Identifier(tagWithNumber: fields.tag, tagClass: .application)
            serializer.appendConstructedNode(identifier: identifier) { inner in
                inner.appendPrimitiveNode(identifier: identifier) { $0.append(contentsOf: fields.bytes) }
                inner.serializeRawBytes(fields.bytes)
            }
            try serializer.serialize(explicitlyTaggedWithTagNumber: 2, tagClass: .contextSpecific) {
                try $0.serialize(fields.number)
            }
            try serializer.serialize(fields.unsigned, explicitlyTaggedWithIdentifier: identifier)
        }
        return text
    }

    static func fraction(_ fields: Fields) throws -> String {
        let date = fields.date
        return try coded {
            let time = try GeneralizedTime(
                year: date[0],
                month: date[1],
                day: date[2],
                hours: date[3],
                minutes: date[4],
                seconds: date[5],
                rawFractionalSeconds: fields.fraction[...]
            )
            var serializer = DER.Serializer()
            try serializer.serialize(time)
            return "\(time.fractionalSeconds) \(hex(time.rawFractionalSeconds)) \(hex(serializer.serializedBytes))"
        }
    }

    static func document(_ fields: Fields) throws -> String {
        try coded {
            var bytes = fields.bytes
            if fields.tag > 30 { for _ in 0..<3 { bytes += bytes } }
            let document = PEMDocument(type: fields.word, derBytes: bytes)
            return Reading.shown(document) + Reading.shown(try PEMDocument(pemString: document.pemString))
        }
    }
}
