import Foundation
import Testing

@testable import ISO_8601_1

@Suite
struct `ISO.8601.1.Duration Tests` {
    @Suite struct Unit {}
    @Suite struct `Edge Case` {}
    @Suite struct Integration {}
}

extension `ISO.8601.1.Duration Tests`.Unit {

    @Test
    func `Create duration with all components`() throws {
        let duration = try ISO.`8601`.`1`.Duration(
            years: 1,
            months: 6,
            days: 15,
            hours: 12,
            minutes: 30,
            seconds: 45,
            nanoseconds: 123_000_000
        )

        #expect(duration.years == 1)
        #expect(duration.months == 6)
        #expect(duration.days == 15)
        #expect(duration.hours == 12)
        #expect(duration.minutes == 30)
        #expect(duration.seconds == 45)
        #expect(duration.nanoseconds == 123_000_000)
    }

    @Test
    func `Create duration with only years`() throws {
        let duration = try ISO.`8601`.`1`.Duration(years: 3)

        #expect(duration.years == 3)
        #expect(duration.months == 0)
        #expect(duration.days == 0)
    }

    @Test
    func `Create duration with only time components`() throws {
        let duration = try ISO.`8601`.`1`.Duration(hours: 2, minutes: 30)

        #expect(duration.hours == 2)
        #expect(duration.minutes == 30)
        #expect(duration.years == 0)
    }

    @Test
    func `Zero duration is recognized`() throws {
        let duration = try ISO.`8601`.`1`.Duration()

        #expect(duration.isZero == true)
    }

    @Test
    func `Non-zero duration is recognized`() throws {
        let duration = try ISO.`8601`.`1`.Duration(seconds: 1)

        #expect(duration.isZero == false)
    }

    @Test
    func `Format duration with all components`() throws {
        let duration = try ISO.`8601`.`1`.Duration(
            years: 3,
            months: 6,
            days: 4,
            hours: 12,
            minutes: 30,
            seconds: 5
        )
        let formatted = duration.description

        #expect(formatted == "P3Y6M4DT12H30M5S")
    }

    @Test
    func `Format duration with only years`() throws {
        let duration = try ISO.`8601`.`1`.Duration(years: 1)

        #expect(duration.description == "P1Y")
    }

    @Test
    func `Format duration with only time`() throws {
        let duration = try ISO.`8601`.`1`.Duration(hours: 5, minutes: 30)

        #expect(duration.description == "PT5H30M")
    }

    @Test
    func `Format duration with only seconds`() throws {
        let duration = try ISO.`8601`.`1`.Duration(seconds: 45)

        #expect(duration.description == "PT45S")
    }

    @Test
    func `Format duration with fractional seconds`() throws {
        let duration = try ISO.`8601`.`1`.Duration(seconds: 5, nanoseconds: 500_000_000)
        let formatted = duration.description

        #expect(formatted.contains("5.5S") || formatted.contains("5.500000000S"))
    }

    @Test
    func `Format zero duration`() throws {
        let duration = try ISO.`8601`.`1`.Duration()

        #expect(duration.description == "PT0S")
    }

    @Test
    func `Parse duration with all components`() throws {
        let duration = try ISO.`8601`.`1`.Duration("P3Y6M4DT12H30M5S")

        #expect(duration.years == 3)
        #expect(duration.months == 6)
        #expect(duration.days == 4)
        #expect(duration.hours == 12)
        #expect(duration.minutes == 30)
        #expect(duration.seconds == 5)
    }

    @Test
    func `Parse duration with only years`() throws {
        let duration = try ISO.`8601`.`1`.Duration("P1Y")

        #expect(duration.years == 1)
        #expect(duration.months == 0)
    }

    @Test
    func `Parse duration with only time`() throws {
        let duration = try ISO.`8601`.`1`.Duration("PT5M")

        #expect(duration.minutes == 5)
        #expect(duration.hours == 0)
        #expect(duration.years == 0)
    }

    @Test
    func `Parse duration with fractional seconds using period`() throws {
        let duration = try ISO.`8601`.`1`.Duration("PT5.5S")

        #expect(duration.seconds == 5)
        #expect(duration.nanoseconds == 500_000_000)
    }

    @Test
    func `Parse duration with fractional seconds using comma`() throws {
        let duration = try ISO.`8601`.`1`.Duration("PT5,5S")

        #expect(duration.seconds == 5)
        #expect(duration.nanoseconds == 500_000_000)
    }

    @Test
    func `Parse zero duration`() throws {
        let duration = try ISO.`8601`.`1`.Duration("PT0S")

        #expect(duration.isZero)
    }

    @Test
    func `Durations with same values are equal`() throws {
        let d1 = try ISO.`8601`.`1`.Duration(years: 1, days: 15)
        let d2 = try ISO.`8601`.`1`.Duration(years: 1, days: 15)

        #expect(d1 == d2)
    }

    @Test
    func `Durations with different values are not equal`() throws {
        let d1 = try ISO.`8601`.`1`.Duration(years: 1, days: 15)
        let d2 = try ISO.`8601`.`1`.Duration(years: 1, days: 16)

        #expect(d1 != d2)
    }
}

extension `ISO.8601.1.Duration Tests`.`Edge Case` {

    @Test
    func `Reject invalid nanoseconds`() throws {
        #expect(throws: ISO.`8601`.`1`.Duration.Error.self) {
            _ = try ISO.`8601`.`1`.Duration(nanoseconds: 1_000_000_000)
        }
    }

    @Test
    func `Accept maximum valid nanoseconds`() throws {
        let duration = try ISO.`8601`.`1`.Duration(nanoseconds: 999_999_999)

        #expect(duration.nanoseconds == 999_999_999)
    }

    @Test
    func `Reject duration without P prefix`() throws {
        #expect(throws: __DurationParserError.self) {
            _ = try ISO.`8601`.`1`.Duration("1Y2M")
        }
    }

    @Test
    func `Reject invalid format`() throws {
        #expect(throws: __DurationParserError.self) {
            _ = try ISO.`8601`.`1`.Duration("PABC")
        }
    }

    @Test
    func `Reject fraction on a component other than seconds`() throws {
        #expect(throws: __DurationParserError.fractionNotOnSeconds) {
            _ = try ISO.`8601`.`1`.Duration("P1.5D")
        }
        #expect(throws: __DurationParserError.fractionNotOnSeconds) {
            _ = try ISO.`8601`.`1`.Duration("PT1,5H")
        }
    }

    @Test
    func `Reject designators out of order`() throws {
        #expect(throws: __DurationParserError.componentOutOfOrder) {
            _ = try ISO.`8601`.`1`.Duration("P1D1Y")
        }
        #expect(throws: __DurationParserError.componentOutOfOrder) {
            _ = try ISO.`8601`.`1`.Duration("PT1S1H")
        }
    }

    @Test
    func `Reject repeated designators`() throws {
        #expect(throws: __DurationParserError.componentOutOfOrder) {
            _ = try ISO.`8601`.`1`.Duration("PT1M2M")
        }
        #expect(throws: __DurationParserError.componentOutOfOrder) {
            _ = try ISO.`8601`.`1`.Duration("P1Y2Y")
        }
        #expect(throws: __DurationParserError.componentOutOfOrder) {
            _ = try ISO.`8601`.`1`.Duration("PT1HT2M")
        }
    }

    @Test
    func `Reject time designator without a time component`() throws {
        #expect(throws: __DurationParserError.expectedComponentDesignator) {
            _ = try ISO.`8601`.`1`.Duration("P1DT")
        }
    }
}

extension `ISO.8601.1.Duration Tests`.Integration {

    @Test
    func `Round-trip full duration`() throws {
        let original = try ISO.`8601`.`1`.Duration(
            years: 1,
            months: 2,
            days: 3,
            hours: 4,
            minutes: 5,
            seconds: 6
        )
        let formatted = original.description
        let parsed = try ISO.`8601`.`1`.Duration(formatted)

        #expect(parsed == original)
    }

    @Test
    func `Round-trip time-only duration`() throws {
        let original = try ISO.`8601`.`1`.Duration(hours: 2, minutes: 30, seconds: 45)
        let formatted = original.description
        let parsed = try ISO.`8601`.`1`.Duration(formatted)

        #expect(parsed == original)
    }

    @Test
    func `Duration encodes to JSON string`() throws {
        let duration = try ISO.`8601`.`1`.Duration(hours: 2, minutes: 30)
        let encoder = JSONEncoder()
        let data = try encoder.encode(duration)
        let string = String(data: data, encoding: .utf8)

        #expect(string?.contains("PT2H30M") == true)
    }

    @Test
    func `Duration decodes from JSON string`() throws {
        let json = Data("\"P1Y2M3D\"".utf8)
        let decoder = JSONDecoder()
        let duration = try decoder.decode(ISO.`8601`.`1`.Duration.self, from: json)

        #expect(duration.years == 1)
        #expect(duration.months == 2)
        #expect(duration.days == 3)
    }
}

extension `ISO.8601.1.Duration Tests`.`Edge Case` {

    @Test(
        arguments: [
            ("P1", .expectedComponentDesignator),
            ("P1X", .expectedComponentDesignator),
            ("P1Dx", .unexpectedTrailingInput),
            ("P9223372036854775808D", .overflow),
        ] as [(String, __DurationParserError)]
    )
    func `Name what is wrong with a duration`(text: String, error: __DurationParserError) {
        #expect(throws: error) { try ISO.`8601`.`1`.Duration(text) }
    }

    @Test
    func `A component that no Int holds is refused`() {
        let large = UInt64.max
        let error = ISO.`8601`.`1`.Duration.Error.componentOutOfRange(Int.max)
        #expect(throws: error) { try ISO.`8601`.`1`.Duration(years: large) }
        #expect(throws: error) { try ISO.`8601`.`1`.Duration(months: large) }
        #expect(throws: error) { try ISO.`8601`.`1`.Duration(days: large) }
        #expect(throws: error) { try ISO.`8601`.`1`.Duration(hours: large) }
        #expect(throws: error) { try ISO.`8601`.`1`.Duration(minutes: large) }
        #expect(throws: error) { try ISO.`8601`.`1`.Duration(seconds: large) }
    }
}

extension `ISO.8601.1.Duration Tests`.Unit {

    @Test
    func `a duration in weeks is read and written`() throws {
        let duration = try ISO.`8601`.`1`.Duration("P3W")

        #expect(duration.weeks == 3)
        #expect(duration.days == 0)
        #expect(!duration.isZero)
        #expect(duration.description == "P3W")
        #expect(duration == (try ISO.`8601`.`1`.Duration(weeks: 3)))
    }

    @Test
    func `a week is seven days in arithmetic`() throws {
        let start = try ISO.`8601`.`1`.DateTime(year: 2026, month: 12, day: 27)
        let duration = try ISO.`8601`.`1`.Duration("P3W")

        #expect(try (start + duration) == ISO.`8601`.`1`.DateTime(year: 2027, month: 1, day: 17))
        #expect(try ((start + duration) - duration) == start)
        #expect(duration.swiftDuration == .seconds(1_814_400))
    }

    @Test(arguments: ["P1Y3W", "P3W1D", "P3W1W", "P3WT1H", "P1D3W"])
    func `weeks stand alone in a text`(text: String) {
        #expect(throws: __DurationParserError.weeksNotAlone) {
            try ISO.`8601`.`1`.Duration(text)
        }
    }

    @Test
    func `weeks stand alone in a value`() {
        #expect(throws: ISO.`8601`.`1`.Duration.Error.weeksNotAlone) {
            try ISO.`8601`.`1`.Duration(weeks: 1, days: 1)
        }
    }
}
