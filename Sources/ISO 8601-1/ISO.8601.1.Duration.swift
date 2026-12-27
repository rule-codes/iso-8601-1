import Byte
import Cursor

extension ISO.`8601`.`1` {

    public struct Duration: Sendable, Hashable {

        public let years: Int

        public let months: Int

        public let days: Int

        public let hours: Int

        public let minutes: Int

        public let seconds: Int

        public let nanoseconds: Int

        public init(
            years: some BinaryInteger = Int.zero,
            months: some BinaryInteger = Int.zero,
            days: some BinaryInteger = Int.zero,
            hours: some BinaryInteger = Int.zero,
            minutes: some BinaryInteger = Int.zero,
            seconds: some BinaryInteger = Int.zero,
            nanoseconds: some BinaryInteger = Int.zero
        ) throws(Error) {
            let nanoseconds = Int(clamping: nanoseconds)
            guard (0..<1_000_000_000).contains(nanoseconds) else {
                throw .nanosecondsOutOfRange(nanoseconds)
            }
            self.init(
                unchecked: (
                    try Self.component(years), try Self.component(months), try Self.component(days),
                    try Self.component(hours), try Self.component(minutes), try Self.component(seconds), nanoseconds
                )
            )
        }

        @usableFromInline
        init(unchecked fields: (years: Int, months: Int, days: Int, hours: Int, minutes: Int, seconds: Int, nanoseconds: Int)) {
            self.years = fields.years
            self.months = fields.months
            self.days = fields.days
            self.hours = fields.hours
            self.minutes = fields.minutes
            self.seconds = fields.seconds
            self.nanoseconds = fields.nanoseconds
        }
    }
}

extension ISO.`8601`.`1`.Duration {

    private static func component(_ value: some BinaryInteger) throws(Error) -> Int {
        guard let component = Int(exactly: value) else { throw .componentOutOfRange(Int(clamping: value)) }
        return component
    }

    public var isZero: Bool {
        [years, months, days, hours, minutes, seconds, nanoseconds].allSatisfy { $0 == 0 }
    }
}

extension ISO.`8601`.`1`.Duration: CustomStringConvertible {

    public var description: String {
        Formatter.format(self)
    }
}

#if !hasFeature(Embedded)
    extension ISO.`8601`.`1`.Duration: Codable {

        public init(from decoder: any Decoder) throws {
            self = try ISO.`8601`.`1`.Duration(try decoder.singleValueContainer().decode(String.self))
        }

        public func encode(to encoder: any Encoder) throws {
            var container = encoder.singleValueContainer()
            try container.encode(description)
        }
    }
#endif

extension ISO.`8601`.`1`.Duration {

    public init(_ string: String) throws(ISO.`8601`.`1`.Duration.Parser.Error) {
        var input = ISO.`8601`.`1`.Text(string)
        let value = try ISO.`8601`.`1`.Duration.Parser<ISO.`8601`.`1`.Text>().parse(&input)
        guard input.isEmpty else { throw .unexpectedTrailingInput }
        self = value
    }
}
