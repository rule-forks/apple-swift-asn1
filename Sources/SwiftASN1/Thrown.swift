import ISO_8824_1
import ISO_8825_1

struct Thrown: ISO.`8825`.`1`.Failure {
    let error: any Swift.Error

    init(_ error: any Swift.Error) {
        self.error = error
    }

    init(_ error: ISO.`8824`.`1`.Error) {
        self.error = ASN1Error(error)
    }
}

extension ASN1Error {
    static func converting<Value>(_ body: () throws(ISO.`8824`.`1`.Error) -> Value) throws -> Value {
        do throws(ISO.`8824`.`1`.Error) {
            return try body()
        } catch {
            throw ASN1Error(error)
        }
    }

    static func trapping<Value>(_ body: () throws -> Value) -> Value {
        do {
            return try body()
        } catch {
            preconditionFailure("\(error)")
        }
    }
}

extension ISO.`8825`.`1`.DER.ImplicitlyTaggable where ASN1Failure == ISO.`8824`.`1`.Error {
    init(reading node: ASN1Node, as identifier: ASN1Identifier) throws {
        self = try ASN1Error.converting { () throws(ISO.`8824`.`1`.Error) in
            try Self(derEncoded: node.base, withIdentifier: identifier.base)
        }
    }

    func write(into coder: inout DER.Serializer, as identifier: ASN1Identifier) throws {
        try ASN1Error.converting { () throws(ISO.`8824`.`1`.Error) in
            try self.serialize(into: &coder.base, withIdentifier: identifier.base)
        }
    }
}

extension ISO.`8825`.`1`.BER.ImplicitlyTaggable where ASN1Failure == ISO.`8824`.`1`.Error {
    init(readingBER node: ASN1Node, as identifier: ASN1Identifier) throws {
        self = try ASN1Error.converting { () throws(ISO.`8824`.`1`.Error) in
            try Self(berEncoded: node.base, withIdentifier: identifier.base)
        }
    }
}

extension Thrown {

    static func wrapping<Value>(_ body: () throws -> Value) throws(Self) -> Value {
        do {
            return try body()
        } catch {
            throw Self(error)
        }
    }

    static func unwrapping<Value>(_ body: () throws(Self) -> Value) throws -> Value {
        do throws(Self) {
            return try body()
        } catch {
            throw error.error
        }
    }
}
