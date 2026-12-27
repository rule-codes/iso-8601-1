@available(macOS 13.0, iOS 16.0, tvOS 16.0, watchOS 9.0, *)
extension ISO.`8601`.`1`.Duration {

    public var swiftDuration: Swift::Duration? {

        guard years == 0, months == 0 else {
            return nil
        }

        let total = (Int128(weeks) * 7 + Int128(days)) * 86400 + Int128(hours) * 3600 + Int128(minutes) * 60 + Int128(seconds)
        guard let totalSeconds = Int(exactly: total) else {
            return nil
        }
        return .seconds(totalSeconds) + .nanoseconds(nanoseconds)
    }

    public init(_ duration: Swift::Duration) throws(ISO.`8601`.`1`.Duration.Error) {
        let attoseconds = duration.attoseconds
        let seconds = attoseconds / 1_000_000_000_000_000_000
        guard let totalSeconds = Int(exactly: seconds) else { throw .componentOutOfRange(Int(clamping: seconds)) }
        let nanoseconds = attoseconds % 1_000_000_000_000_000_000 / 1_000_000_000
        let hours = totalSeconds / 3600
        let remainingAfterHours = totalSeconds % 3600
        let minutes = remainingAfterHours / 60
        let secs = remainingAfterHours % 60

        try self.init(
            years: 0,
            months: 0,
            days: 0,
            hours: hours,
            minutes: minutes,
            seconds: secs,
            nanoseconds: nanoseconds
        )
    }
}
