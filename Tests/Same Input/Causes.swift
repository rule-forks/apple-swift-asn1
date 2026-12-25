extension Input {
    static let causes: [(name: String, without: (Input) -> Input)] = [
        (
            "a fraction of a second that is not digits",
            { input in
                var input = input
                input.fields.fraction = input.fields.fraction.filter { (48...57).contains($0) }
                return input
            }
        ),
        (
            "a fraction of a second below 0.0001",
            { input in
                var input = input
                if input.fields.seconds > 0, input.fields.seconds < 0.0001 { input.fields.seconds = 0 }
                return input
            }
        ),
        (
            "an equals sign out of place in PEM",
            { input in
                var input = input
                input.pem = padded(input.pem)
                return input
            }
        ),
    ]

    /// The text with every `=` of a body whose padding is not RFC 4648's replaced by `A`, so that no line changes length.
    /// A boundary is taken where the original finds it: anywhere in a line, also beside another one.
    static func padded(_ pem: String) -> String {
        var scalars = Array(pem.unicodeScalars)
        var body: [Int] = []
        var inside = false
        var start = 0
        for end in 0...scalars.count where end == scalars.count || scalars[end] == "\n" {
            let places = (start..<end).filter { scalars[$0] != "\r" }
            start = end + 1
            func first(_ marker: String) -> Int? {
                places.indices.first { places[$0...].lazy.map { scalars[$0] }.starts(with: marker.unicodeScalars) }
            }
            let ending = first("-----END ")
            if inside, let ending {
                body += places[..<ending]
                let text = body.map { scalars[$0] }
                let trailing = text.reversed().prefix { $0 == "=" }.count
                let total = text.filter { $0 == "=" }.count
                if total != trailing || trailing > 2 || (total > 0 && text.count % 4 != 0) {
                    for place in body where scalars[place] == "=" { scalars[place] = "A" }
                }
                inside = false
            } else if inside {
                body += places
            }
            if first("-----BEGIN ") != nil {
                inside = true
                body = []
            }
        }
        return String(String.UnicodeScalarView(scalars))
    }
}
