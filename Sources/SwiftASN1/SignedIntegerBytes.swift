import ISO_8824
import ISO_8825

struct SignedIntegerBytes: ISO.`8825`.Integer.Representable {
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
        _ body: (ArraySlice<UInt8>) throws(E) -> ReturnType
    ) throws(E) -> ReturnType {
        try body(self.bytes)
    }
}
