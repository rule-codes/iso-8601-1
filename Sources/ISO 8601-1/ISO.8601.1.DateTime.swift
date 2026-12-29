import Byte
import Cursor
public import Time

extension ISO.`8601`.`1` {

    public struct DateTime: Sendable {

        public let date: CalendarDate

        public let hour: Int

        public let minute: Int

        public let second: Int

        public let nanoseconds: Int

        public let offset: Timezone.Offset

        public init(
            date: CalendarDate,
            hour: some BinaryInteger = Int.zero,
            minute: some BinaryInteger = Int.zero,
            second: some BinaryInteger = Int.zero,
            nanoseconds: some BinaryInteger = Int.zero,
            offset: Timezone.Offset = .utc
        ) throws(Error) {
            let hour = Int(clamping: hour)
            let minute = Int(clamping: minute)
            let second = Int(clamping: second)
            let nanoseconds = Int(clamping: nanoseconds)
            guard (0...23).contains(hour) else { throw .hourOutOfRange(hour) }
            guard (0...59).contains(minute) else { throw .minuteOutOfRange(minute) }
            guard (0...59).contains(second) else { throw .secondOutOfRange(second) }
            guard (0..<1_000_000_000).contains(nanoseconds) else {
                throw .nanosecondsOutOfRange(nanoseconds)
            }
            self.date = date
            self.hour = hour
            self.minute = minute
            self.second = second
            self.nanoseconds = nanoseconds
            self.offset = offset
        }
    }
}

extension ISO.`8601`.`1`.DateTime {

    public init(
        year: some BinaryInteger,
        month: some BinaryInteger,
        day: some BinaryInteger,
        hour: some BinaryInteger = Int.zero,
        minute: some BinaryInteger = Int.zero,
        second: some BinaryInteger = Int.zero,
        nanoseconds: some BinaryInteger = Int.zero,
        offset: ISO.`8601`.`1`.Timezone.Offset = .utc
    ) throws(Error) {
        let date: ISO.`8601`.`1`.CalendarDate
        do throws(ISO.`8601`.`1`.CalendarDate.Error) {
            date = try ISO.`8601`.`1`.CalendarDate(year: year, month: month, day: day)
        } catch {
            throw .date(error)
        }
        try self.init(
            date: date,
            hour: hour,
            minute: minute,
            second: second,
            nanoseconds: nanoseconds,
            offset: offset
        )
    }
}

extension ISO.`8601`.`1`.DateTime {

    public init(
        _ instant: Time.Instant,
        offset: ISO.`8601`.`1`.Timezone.Offset = .utc
    ) throws(Error) {
        let local = Int128(instant.seconds) &+ Int128(offset.seconds)
        let secondOfDay = Int((local % 86_400 + 86_400) % 86_400)
        let date: ISO.`8601`.`1`.CalendarDate
        do throws(ISO.`8601`.`1`.CalendarDate.Error) {
            date = try ISO.`8601`.`1`.CalendarDate(
                daysSinceUnixEpoch: Int(clamping: (local &- Int128(secondOfDay)) / 86_400)
            )
        } catch {
            throw .date(error)
        }
        try self.init(
            date: date,
            hour: secondOfDay / 3_600,
            minute: secondOfDay % 3_600 / 60,
            second: secondOfDay % 60,
            nanoseconds: instant.nanoseconds,
            offset: offset
        )
    }

    public init(clampingSecondsSinceUnixEpoch seconds: some BinaryInteger) {
        let seconds = Int128(clamping: seconds)
        let secondOfDay = Int(truncatingIfNeeded: (seconds % 86_400 + 86_400) % 86_400)
        date = ISO.`8601`.`1`.CalendarDate(clampingDaysSinceUnixEpoch: seconds / 86_400 - (seconds % 86_400 < 0 ? 1 : 0))
        hour = secondOfDay / 3_600
        minute = secondOfDay % 3_600 / 60
        second = secondOfDay % 60
        nanoseconds = 0
        offset = .utc
    }

    public var instant: Time.Instant {
        Time.Instant(
            _unchecked: (),
            secondsSinceUnixEpoch: Int64(localSeconds &- offset.seconds),
            nanosecondFraction: Int32(truncatingIfNeeded: nanoseconds)
        )
    }
}

extension ISO.`8601`.`1`.DateTime {

    var secondOfDay: Int {
        hour &* 3_600 &+ minute &* 60 &+ second
    }

    var localSeconds: Int {
        date.daysSinceUnixEpoch &* 86_400 &+ secondOfDay
    }

    var nanosecondsSinceUnixEpoch: Int128 {
        Int128(localSeconds &- offset.seconds) &* 1_000_000_000 &+ Int128(nanoseconds)
    }
}

extension ISO.`8601`.`1`.DateTime: Hashable, Comparable {

    public static func == (lhs: Self, rhs: Self) -> Bool {
        lhs.nanosecondsSinceUnixEpoch == rhs.nanosecondsSinceUnixEpoch
    }

    public static func < (lhs: Self, rhs: Self) -> Bool {
        lhs.nanosecondsSinceUnixEpoch < rhs.nanosecondsSinceUnixEpoch
    }

    public func hash(into hasher: inout Hasher) {
        hasher.combine(nanosecondsSinceUnixEpoch)
    }
}

extension ISO.`8601`.`1`.DateTime: CustomStringConvertible {

    public var description: String {
        Formatter.format(self, timezone: offset == .utc ? .utc : .offset(extended: true))
    }
}

#if !hasFeature(Embedded)
    extension ISO.`8601`.`1`.DateTime: Codable {

        public init(from decoder: any Decoder) throws {
            self = try ISO.`8601`.`1`.DateTime(try decoder.singleValueContainer().decode(String.self))
        }

        public func encode(to encoder: any Encoder) throws {
            var container = encoder.singleValueContainer()
            try container.encode(description)
        }
    }
#endif

extension ISO.`8601`.`1`.DateTime {

    public init(_ string: String) throws(ISO.`8601`.`1`.DateTime.Parser.Error) {
        var input = ISO.`8601`.`1`.Text(string)
        let value = try ISO.`8601`.`1`.DateTime.Parser<ISO.`8601`.`1`.Text>().parse(&input)
        guard input.isEmpty else { throw .unexpectedTrailingInput }
        self = value
    }
}
