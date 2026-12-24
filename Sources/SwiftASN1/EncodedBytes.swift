import ISO_8824_1
import ISO_8825_1

struct EncodedBytes: ISO.`8825`.`1`.DER.Serializable {
    let bytes: ArraySlice<UInt8>
}

extension EncodedBytes {

    func serialize(into coder: inout ISO.`8825`.`1`.DER.Serializer) throws(ISO.`8824`.`1`.Error) {
        coder.serializeRawBytes(self.bytes)
    }
}
