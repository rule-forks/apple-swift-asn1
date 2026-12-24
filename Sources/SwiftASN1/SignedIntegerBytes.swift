import ISO_8824_1
import ISO_8825_1

struct SignedIntegerBytes: ISO.`8825`.`1`.Integer.Representable {
    let bytes: ArraySlice<UInt8>

    init(derIntegerBytes: ArraySlice<UInt8>) {
        self.bytes = derIntegerBytes
    }

    init(berIntegerBytes: ArraySlice<UInt8>) {
        self.bytes = berIntegerBytes
    }
}

extension SignedIntegerBytes {

    static var isSigned: Bool { true }

    func withBigEndianIntegerBytes<ReturnType, E: Swift.Error>(
        _ body: (Span<UInt8>) throws(E) -> ReturnType
    ) throws(E) -> ReturnType {
        try body(self.bytes.span)
    }
}
