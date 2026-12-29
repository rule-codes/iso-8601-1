extension ISO.`8601`.`1`.DateTime {

    public enum Formatter {}
}

extension ISO.`8601`.`1`.DateTime.Formatter {

    public static func format(
        _ value: ISO.`8601`.`1`.DateTime,
        date: Date = .calendar(extended: true),
        time: Time = .time(extended: true),
        timezone: Timezone = .utc,
        fraction: Fraction = .trimmed
    ) -> String {
        let seconds =
            switch (time, timezone) {
            case (.time, .utc):
                value.localSeconds &- value.offset.seconds

            case (.none, _), (.time, .none), (.time, .offset):
                value.localSeconds
            }
        let secondOfDay = (seconds % 86_400 + 86_400) % 86_400
        let days = (seconds &- secondOfDay) / 86_400
        var text = ""
        text.reserveCapacity(36)
        append(days: days, format: date, to: &text)
        if case .time(let extended) = time {
            text += "T"
            append(secondOfDay: secondOfDay, extended: extended, to: &text)
            text += ISO.`8601`.`1`.Numeral.fraction(nanoseconds: value.nanoseconds, format: fraction)
            text += formatTimezone(value.offset, format: timezone)
        }
        return text
    }
}

extension ISO.`8601`.`1`.DateTime.Formatter {

    private static func append(days: Int, format: Date, to text: inout String) {
        let date = ISO.`8601`.`1`.CalendarDate(unchecked: ISO.`8601`.`1`.CalendarDate.civil(daysSinceUnixEpoch: days))
        switch format {
        case .calendar(let extended):
            let separator = extended ? "-" : ""
            text += ISO.`8601`.`1`.Numeral.padded(date.year, width: 4)
            text += separator
            text += ISO.`8601`.`1`.Numeral.padded(date.month, width: 2)
            text += separator
            text += ISO.`8601`.`1`.Numeral.padded(date.day, width: 2)

        case .week(let extended):
            let week = ISO.`8601`.`1`.WeekDate(date)
            let separator = extended ? "-" : ""
            text += ISO.`8601`.`1`.Numeral.padded(week.weekYear, width: 4)
            text += separator
            text += "W"
            text += ISO.`8601`.`1`.Numeral.padded(week.week, width: 2)
            text += separator
            text += String(week.weekday)

        case .ordinal(let extended):
            text += ISO.`8601`.`1`.Numeral.padded(date.year, width: 4)
            text += extended ? "-" : ""
            text += ISO.`8601`.`1`.Numeral.padded(date.ordinalDay, width: 3)
        }
    }

    private static func append(secondOfDay: Int, extended: Bool, to text: inout String) {
        let separator = extended ? ":" : ""
        text += ISO.`8601`.`1`.Numeral.padded(secondOfDay / 3_600, width: 2)
        text += separator
        text += ISO.`8601`.`1`.Numeral.padded(secondOfDay % 3_600 / 60, width: 2)
        text += separator
        text += ISO.`8601`.`1`.Numeral.padded(secondOfDay % 60, width: 2)
    }

    private static func formatTimezone(_ offset: ISO.`8601`.`1`.Timezone.Offset, format: Timezone) -> String {
        switch format {
        case .none: ""
        case .utc: "Z"
        case .offset(let extended): offset.formatted(extended: extended)
        }
    }
}
