import Foundation
import Testing
import Time

@testable import ISO_8601_1

@Suite
struct `ISO.8601.1.Formatter Tests` {
    @Suite struct Unit {}
    @Suite struct `Edge Case` {}
    @Suite struct Integration {}
}

extension `ISO.8601.1.Formatter Tests`.Unit {

    @Test
    func `Format calendar date extended`() throws {
        let dt = try ISO.`8601`.`1`.DateTime(year: 2024, month: 1, day: 15)
        let formatted = ISO.`8601`.`1`.DateTime.Formatter.format(
            dt,
            date: .calendar(extended: true),
            time: .none
        )

        #expect(formatted == "2024-01-15")
    }

    @Test
    func `Format calendar date basic`() throws {
        let dt = try ISO.`8601`.`1`.DateTime(year: 2024, month: 1, day: 15)
        let formatted = ISO.`8601`.`1`.DateTime.Formatter.format(
            dt,
            date: .calendar(extended: false),
            time: .none
        )

        #expect(formatted == "20240115")
    }

    @Test
    func `Format week date extended`() throws {
        let dt = try ISO.`8601`.`1`.DateTime(year: 2024, month: 1, day: 15)
        let formatted = ISO.`8601`.`1`.DateTime.Formatter.format(
            dt,
            date: .week(extended: true),
            time: .none
        )

        #expect(formatted.hasPrefix("2024-W"))
    }

    @Test
    func `Format week date basic`() throws {
        let dt = try ISO.`8601`.`1`.DateTime(year: 2024, month: 1, day: 15)
        let formatted = ISO.`8601`.`1`.DateTime.Formatter.format(
            dt,
            date: .week(extended: false),
            time: .none
        )

        #expect(formatted.hasPrefix("2024W"))
        #expect(!formatted.contains("-"))
    }

    @Test
    func `Format ordinal date extended`() throws {
        let dt = try ISO.`8601`.`1`.DateTime(year: 2024, month: 2, day: 8)
        let formatted = ISO.`8601`.`1`.DateTime.Formatter.format(
            dt,
            date: .ordinal(extended: true),
            time: .none
        )

        #expect(formatted == "2024-039")
    }

    @Test
    func `Format ordinal date basic`() throws {
        let dt = try ISO.`8601`.`1`.DateTime(year: 2024, month: 2, day: 8)
        let formatted = ISO.`8601`.`1`.DateTime.Formatter.format(
            dt,
            date: .ordinal(extended: false),
            time: .none
        )

        #expect(formatted == "2024039")
    }

    @Test
    func `Format time extended`() throws {
        let dt = try ISO.`8601`.`1`.DateTime(
            year: 2024,
            month: 1,
            day: 15,
            hour: 12,
            minute: 30,
            second: 45
        )
        let formatted = ISO.`8601`.`1`.DateTime.Formatter.format(
            dt,
            date: .calendar(extended: true),
            time: .time(extended: true),
            timezone: .none
        )

        #expect(formatted == "2024-01-15T12:30:45")
    }

    @Test
    func `Format time basic`() throws {
        let dt = try ISO.`8601`.`1`.DateTime(
            year: 2024,
            month: 1,
            day: 15,
            hour: 12,
            minute: 30,
            second: 45
        )
        let formatted = ISO.`8601`.`1`.DateTime.Formatter.format(
            dt,
            date: .calendar(extended: false),
            time: .time(extended: false),
            timezone: .none
        )

        #expect(formatted == "20240115T123045")
    }

    @Test
    func `Format with UTC timezone`() throws {
        let dt = try ISO.`8601`.`1`.DateTime(
            year: 2024,
            month: 1,
            day: 15,
            hour: 12,
            minute: 30
        )
        let formatted = ISO.`8601`.`1`.DateTime.Formatter.format(
            dt,
            date: .calendar(extended: true),
            time: .time(extended: true),
            timezone: .utc
        )

        #expect(formatted == "2024-01-15T12:30:00Z")
    }

    @Test
    func `Format with offset timezone extended`() throws {
        let dt = try ISO.`8601`.`1`.DateTime(Time.Instant(secondsSinceUnixEpoch: 1_705_324_200), offset: .init(seconds: 19800))
        let formatted = ISO.`8601`.`1`.DateTime.Formatter.format(
            dt,
            date: .calendar(extended: true),
            time: .time(extended: true),
            timezone: .offset(extended: true)
        )

        #expect(formatted.hasSuffix("+05:30"))
    }

    @Test
    func `Format with offset timezone basic`() throws {
        let dt = try ISO.`8601`.`1`.DateTime(Time.Instant(secondsSinceUnixEpoch: 1_705_324_200), offset: .init(seconds: 19800))
        let formatted = ISO.`8601`.`1`.DateTime.Formatter.format(
            dt,
            date: .calendar(extended: true),
            time: .time(extended: true),
            timezone: .offset(extended: false)
        )

        #expect(formatted.hasSuffix("+0530"))
    }

    @Test
    func `Format with negative offset`() throws {
        let dt = try ISO.`8601`.`1`.DateTime(Time.Instant(secondsSinceUnixEpoch: 1_705_324_200), offset: .init(seconds: -18000))
        let formatted = ISO.`8601`.`1`.DateTime.Formatter.format(
            dt,
            date: .calendar(extended: true),
            time: .time(extended: true),
            timezone: .offset(extended: true)
        )

        #expect(formatted.hasSuffix("-05:00"))
    }

    @Test
    func `Default format uses extended calendar with UTC`() throws {
        let dt = try ISO.`8601`.`1`.DateTime(
            year: 2024,
            month: 1,
            day: 15,
            hour: 12,
            minute: 30,
            second: 45
        )
        let formatted = dt.description

        #expect(formatted == "2024-01-15T12:30:45Z")
    }

    @Test
    func `Format basic complete datetime`() throws {
        let dt = try ISO.`8601`.`1`.DateTime(
            year: 2024,
            month: 1,
            day: 15,
            hour: 12,
            minute: 30,
            second: 45
        )
        let formatted = ISO.`8601`.`1`.DateTime.Formatter.format(
            dt,
            date: .calendar(extended: false),
            time: .time(extended: false),
            timezone: .utc
        )

        #expect(formatted == "20240115T123045Z")
    }

    @Test
    func `Format week date with time`() throws {
        let dt = try ISO.`8601`.`1`.DateTime(
            year: 2024,
            month: 1,
            day: 15,
            hour: 14,
            minute: 30
        )
        let formatted = ISO.`8601`.`1`.DateTime.Formatter.format(
            dt,
            date: .week(extended: true),
            time: .time(extended: true),
            timezone: .utc
        )

        #expect(formatted.contains("W"))
        #expect(formatted.contains("T"))
        #expect(formatted.hasSuffix("Z"))
    }
}

extension `ISO.8601.1.Formatter Tests`.`Edge Case` {

    @Test
    func `A moment that falls before year 0 in UTC is written with a minus sign`() throws {
        let value = try ISO.`8601`.`1`.DateTime(year: 0, month: 1, day: 1, minute: 30, offset: .init(seconds: 3_600))
        #expect(ISO.`8601`.`1`.DateTime.Formatter.format(value) == "-0001-12-31T23:30:00Z")
    }

    @Test
    func `A moment that falls after year 9999 in UTC is written with five digits`() throws {
        let value = try ISO.`8601`.`1`.DateTime(year: 9_999, month: 12, day: 31, hour: 23, minute: 30, offset: .init(seconds: -86_340))
        #expect(ISO.`8601`.`1`.DateTime.Formatter.format(value) == "10000-01-01T23:29:00Z")
    }
}
