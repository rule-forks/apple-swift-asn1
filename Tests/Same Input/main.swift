import SwiftASN1

Same(
    make: Input.init,
    show: \.shown,
    causes: Input.causes,
    operations: [
        ("parse as DER, and write what was read", { input in try coded { try Reading.tree(DER.parse(input.bytes)) } }),
        ("parse as BER, and write what was read", { input in try coded { try Reading.tree(BER.parse(input.bytes)) } }),
        ("read DER values of every type", { input in try coded { try Reading.values(DER.parse(input.bytes), ber: false) } }),
        ("read BER values of every type", { input in try coded { try Reading.values(BER.parse(input.bytes), ber: true) } }),
        ("read with the functions of DER", { input in try coded { try Reading.distinguished(DER.parse(input.bytes), input) } }),
        ("read with the functions of BER", { input in try coded { try Reading.basic(BER.parse(input.bytes), input) } }),
        ("write values", { Writing.values($0.fields) }),
        ("write a time with a fraction given as bytes", { try Writing.fraction($0.fields) }),
        ("read a PEM document", { try Reading.document($0.pem) }),
        ("read PEM documents", { try Reading.documents($0.pem) }),
        ("write a PEM document, and read it again", { try Writing.document($0.fields) }),
    ]
).run()

/// The code of a refusal, which is all of an error that is compared: its words name the file that refused.
func code(_ error: any Swift.Error) -> String {
    (error as? ASN1Error)?.code.description ?? "another error"
}

struct Refused: Swift.Error, CustomStringConvertible {
    let description: String
}

func coded<Value>(_ body: () throws -> Value) throws -> Value {
    do {
        return try body()
    } catch {
        throw Refused(description: code(error))
    }
}

func hex(_ bytes: some Sequence<UInt8>) -> String {
    let digits: [Character] = Array("0123456789abcdef")
    var text = ""
    for byte in bytes {
        text.append(digits[Int(byte >> 4)])
        text.append(digits[Int(byte & 15)])
    }
    return text
}
