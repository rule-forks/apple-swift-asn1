import ISO_8824_1
import ISO_8825_1

struct UnreadNode: ISO.`8825`.`1`.BER.Parseable {
    let node: ISO.`8825`.`1`.Node

    init(derEncoded node: ISO.`8825`.`1`.Node) {
        self.node = node
    }
}
