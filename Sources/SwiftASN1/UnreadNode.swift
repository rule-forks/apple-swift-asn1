import ISO_8824
import ISO_8825

struct UnreadNode: ISO.`8825`.BER.Parseable {
    let node: ISO.`8825`.Node

    init(derEncoded node: ISO.`8825`.Node) {
        self.node = node
    }
}
