/// The content of a primitive node of each universal tag, at and beside the edges of what its type allows.
enum Content {
    static func bytes(_ random: inout Random, upTo: Int) -> [UInt8] {
        let count = random.chance(3) ? random.pick([63, 64, 127, 128, 255, 256, 1000]) : random.number(0...upTo)
        return (0..<count).map { _ in UInt8(random.number(0...255)) }
    }

    static func of(_ number: UInt, _ random: inout Random) -> [UInt8] {
        switch number {
        case 1:
            if random.chance(80) { return [random.pick([0, 0xFF, 0xFF, 1])] }
            return bytes(&random, upTo: 2)
        case 2, 10:
            if random.chance(50) {
                var content: [UInt8] = [random.pick([0, 1, 0x7F, 0x80, 0xFF])]
                for _ in 0..<random.number(0...9) { content.append(UInt8(random.number(0...255))) }
                return content
            }
            return bytes(&random, upTo: 10)
        case 3:
            var content = [UInt8(random.chance(85) ? random.number(0...7) : random.number(0...255))] + bytes(&random, upTo: 6)
            if content.count > 1, random.chance(60), content[0] < 8 {
                content[content.count - 1] &= 0xFF << content[0]
            }
            return random.chance(3) ? [] : content
        case 5: return random.chance(90) ? [] : bytes(&random, upTo: 2)
        case 6:
            var content: [UInt8] = []
            for _ in 0..<random.number(0...6) {
                let value: UInt = random.pick([0, 1, 39, 40, 47, 79, 80, 100, 127, 128, 840, 113_549, 1 << 32, UInt.max - 80, UInt.max])
                content += base128(value)
            }
            if random.chance(8) { content.append(random.pick([0x80, 0x81, 0xFF])) }
            if random.chance(4) { content.insert(0x80, at: 0) }
            return content
        case 23: return Array(Text.time(&random, yearDigits: 2).utf8)
        case 24: return Array(Text.time(&random, yearDigits: 4).utf8)
        case 18, 19, 22, 26:
            if random.chance(75) { return Array(Text.word(&random).utf8) }
            return bytes(&random, upTo: 8)
        default:
            if random.chance(50) { return Array(Text.word(&random).utf8) }
            return bytes(&random, upTo: 12)
        }
    }

    static func base128(_ value: UInt) -> [UInt8] {
        var digits: [UInt8] = []
        var rest = value
        repeat {
            digits.insert(UInt8(rest & 0x7F) | (digits.isEmpty ? 0 : 0x80), at: 0)
            rest >>= 7
        } while rest > 0
        return digits
    }
}

enum Text {
    static func word(_ random: inout Random) -> String {
        let plain: [Character] = Array("abcXYZ019 '()+,-./")
        let other: [Character] = Array(":=?*&@_\u{0}\u{7F}é€😀")
        let count = random.number(0...10)
        return String((0..<count).map { _ in random.chance(90) ? random.pick(plain) : random.pick(other) })
    }

    static func two(_ value: Int) -> String {
        value < 10 ? "0\(value)" : "\(value)"
    }

    static func time(_ random: inout Random, yearDigits: Int) -> String {
        var text = yearDigits == 2 ? two(random.number(0...99)) : "\(random.pick([0, 1, 1949, 1950, 2000, 2024, 2025, 2100, 9999]))"
        if yearDigits == 4 { while text.count < 4 { text = "0" + text } }
        text += two(random.chance(90) ? random.number(1...12) : random.pick([0, 13, 99]))
        text += two(random.chance(90) ? random.number(1...28) : random.pick([0, 29, 30, 31, 32]))
        text += two(random.chance(92) ? random.number(0...23) : random.pick([24, 60]))
        text += two(random.chance(92) ? random.number(0...59) : 60)
        if random.chance(92) { text += two(random.chance(92) ? random.number(0...59) : random.pick([60, 61, 62])) }
        if yearDigits == 4, random.chance(30) {
            text += random.chance(90) ? "." : ","
            let digits = random.chance(5) ? 25 : random.number(0...4)
            for _ in 0..<digits { text += "\(random.number(0...9))" }
            if random.chance(40) { text += "\(random.number(1...9))" }
        }
        if random.chance(93) { text += "Z" } else { text += random.pick(["", "+0100", "z", "-0000", "ZZ"]) }
        if random.chance(4) {
            var characters = Array(text)
            characters[random.number(0...(characters.count - 1))] = random.pick(["a", "-", "+", " ", ".", ":"])
            text = String(characters)
        }
        return text
    }

    static let names = ["CERTIFICATE", "PRIVATE KEY", "PUBLIC KEY", "X", "", "A B-C", "é", "lower case", "A--B"]

    static func document(_ random: inout Random) -> String {
        let name = random.pick(names)
        let alphabet: [Character] = Array("ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/")
        let groups = random.chance(15) ? random.pick([15, 16, 17, 32, 33]) : random.number(0...6)
        var body: [Character] = (0..<(groups * 4)).map { _ in random.pick(alphabet) }
        if !body.isEmpty, random.chance(40) {
            body[body.count - 1] = "="
            if random.chance(50) { body[body.count - 2] = "=" }
        }
        var lines = ["-----BEGIN \(name)-----"]
        var start = 0
        while start < body.count {
            lines.append(String(body[start..<min(start + 64, body.count)]))
            start += 64
        }
        lines.append("-----END \(random.chance(5) ? random.pick(names) : name)-----")
        return lines.joined(separator: random.chance(20) ? "\r\n" : "\n")
    }

    static func pem(_ random: inout Random) -> String {
        var text = document(&random)
        if random.chance(8) {
            text = random.pick(["", "before\n", "\n", " "]) + text + random.pick(["", "\n", "\r\n", "after", "\n\n"])
        }
        if random.chance(8) { text += random.pick(["\n", "", "\r\n"]) + document(&random) }
        if random.chance(30) {
            var scalars = Array(text.unicodeScalars)
            let changes = random.number(1...2)
            for _ in 0..<changes where !scalars.isEmpty {
                let place = random.number(0...(scalars.count - 1))
                switch random.number(0...3) {
                case 0: scalars.remove(at: place)
                case 1: scalars.insert(random.pick(["=", "A", " ", "\n", "\r", "-", "é", "\t", "\u{0}"]), at: place)
                case 2: scalars[place] = random.pick(["=", "A", "R", " ", "\n", "-", "_", "*"])
                default: scalars.removeSubrange(place...)
                }
            }
            text = String(String.UnicodeScalarView(scalars))
        }
        return text
    }
}
