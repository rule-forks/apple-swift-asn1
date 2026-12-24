import ISO_8824
import ISO_8825

struct EncodedBytes: ISO.`8825`.DER.Serializable {
    let bytes: ArraySlice<UInt8>
}

extension EncodedBytes {

    func serialize(into coder: inout ISO.`8825`.DER.Serializer) throws(ISO.`8824`.Error) {
        coder.serializeRawBytes(self.bytes)
    }
}
