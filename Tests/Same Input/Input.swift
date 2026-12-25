/// One input: the bytes of a tree in BER or DER, a PEM text, and the arguments of the values that are written.
struct Input {
    var bytes: [UInt8]
    var pem: String
    var fields: Fields
    var choice: Int

    var shown: String {
        "bytes \(hex(bytes))\nPEM \(String(reflecting: pem))\nfields \(fields)\nchoice \(choice)"
    }

    init(_ random: inout Random) {
        choice = random.number(0...3)
        bytes = random.chance(2) ? Encoding.deep(&random) : Encoding.tree(&random, depth: 0)
        if random.chance(45) { Encoding.alter(&bytes, &random) }
        if random.chance(10) { Encoding.alter(&bytes, &random) }
        fields = Fields(&random)
        pem = Text.pem(&random)
    }
}

enum Encoding {
    static func identifier(_ number: UInt, _ tagClass: Int, constructed: Bool) -> [UInt8] {
        let first = UInt8(tagClass << 6) | (constructed ? 0x20 : 0)
        if number < 31 { return [first | UInt8(number)] }
        var digits: [UInt8] = []
        var rest = number
        repeat {
            digits.insert(UInt8(rest & 0x7F) | (digits.isEmpty ? 0 : 0x80), at: 0)
            rest >>= 7
        } while rest > 0
        return [first | 31] + digits
    }

    static func length(_ count: Int, _ random: inout Random) -> [UInt8] {
        var octets: [UInt8] = []
        var rest = count
        repeat {
            octets.insert(UInt8(rest & 0xFF), at: 0)
            rest >>= 8
        } while rest > 0
        if random.chance(2) { return [0x80 | UInt8(octets.count + 1), 0] + octets }
        if count < 128 { return random.chance(2) ? [0x81, UInt8(count)] : [UInt8(count)] }
        return [0x80 | UInt8(octets.count)] + octets
    }

    static func node(
        _ number: UInt,
        _ tagClass: Int,
        constructed: Bool,
        _ content: [UInt8],
        _ random: inout Random
    ) -> [UInt8] {
        let tag = identifier(number, tagClass, constructed: constructed)
        if constructed, random.chance(4) { return tag + [0x80] + content + [0, 0] }
        return tag + length(content.count, &random) + content
    }

    static let universal: [UInt] = [1, 2, 2, 2, 3, 3, 4, 5, 6, 6, 10, 12, 18, 19, 20, 22, 23, 23, 24, 24, 26, 28, 30]

    static func tree(_ random: inout Random, depth: Int) -> [UInt8] {
        if depth < 4, random.chance(depth == 0 ? 60 : 25) {
            var content: [UInt8] = []
            let count = random.number(0...5)
            if random.chance(12) {
                // Members of one kind, for the readers of a sequence and a set of one type.
                let members = (0..<count).map { _ in leaf(2, &random) }
                for member in random.chance(70) ? members.sorted(by: { $0.lexicographicallyPrecedes($1) }) : members {
                    content += member
                }
            } else {
                for _ in 0..<count { content += tree(&random, depth: depth + 1) }
            }
            if random.chance(70) {
                return node(random.chance(75) ? 16 : 17, 0, constructed: true, content, &random)
            }
            return node(UInt(random.number(0...3)), random.number(1...3), constructed: true, content, &random)
        }
        return leaf(random.pick(universal), &random)
    }

    static func leaf(_ number: UInt, _ random: inout Random) -> [UInt8] {
        let content = Content.of(number, &random)
        if [3, 4, 12, 19, 22, 23, 24].contains(number), random.chance(4) {
            // A string in pieces, which BER allows.
            let middle = content.count / 2
            var pieces = node(number, 0, constructed: false, Array(content[..<middle]), &random)
            pieces += node(number, 0, constructed: false, Array(content[middle...]), &random)
            return node(number, 0, constructed: true, pieces, &random)
        }
        if random.chance(8) {
            // Another tag than the content's own type, for the readers of a tagged value.
            let tagNumber = random.chance(80) ? UInt(random.number(0...3)) : random.pick([30, 31, 127, 128, 1 << 32, UInt.max])
            return node(tagNumber, random.number(1...3), constructed: false, content, &random)
        }
        return node(number, 0, constructed: false, content, &random)
    }

    /// A tree nested at and beyond the depth that a reader allows, with stated lengths or without.
    static func deep(_ random: inout Random) -> [UInt8] {
        let levels = random.pick([8, 30, 48, 49, 50, 51, 52, 60, 200, 1000, 5000])
        let inner = leaf(5, &random)
        if levels > 200 || random.chance(30) {
            var bytes: [UInt8] = []
            for _ in 0..<levels { bytes += [0x30, 0x80] }
            bytes += inner
            for _ in 0..<levels { bytes += [0, 0] }
            return bytes
        }
        var content = inner
        for _ in 0..<levels { content = node(16, 0, constructed: true, content, &random) }
        return content
    }

    static func alter(_ bytes: inout [UInt8], _ random: inout Random) {
        guard !bytes.isEmpty else {
            bytes = [UInt8(random.number(0...255))]
            return
        }
        let place = random.chance(40) ? random.number(0...min(3, bytes.count - 1)) : random.number(0...(bytes.count - 1))
        switch random.number(0...6) {
        case 0: bytes[place] = UInt8(random.number(0...255))
        case 1: bytes[place] &+= random.chance(50) ? 1 : 255
        case 2: bytes[place] ^= random.pick([0x20, 0x80, 0x40, 0x1F])
        case 3: bytes.removeSubrange(place...)
        case 4: bytes.insert(random.pick([0, 0x80, 0xFF, 0x30, 0x1F, 0x81]), at: place)
        case 5: bytes.remove(at: place)
        default: bytes += random.chance(50) ? [0, 0] : [5, 0]
        }
    }
}
