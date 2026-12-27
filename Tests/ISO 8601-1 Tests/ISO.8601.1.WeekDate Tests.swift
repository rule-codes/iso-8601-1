import Foundation
import Testing

@testable import ISO_8601_1

@Suite
struct `ISO.8601.1.WeekDate Tests` {
    @Suite struct Unit {}
    @Suite struct `Edge Case` {}
    @Suite struct Integration {}
}

extension `ISO.8601.1.WeekDate Tests`.Unit {

    @Test
    func `Create week date`() throws {
        let weekDate = try ISO.`8601`.`1`.WeekDate(weekYear: 2024, week: 3, weekday: 1)

        #expect(weekDate.weekYear == 2024)
        #expect(weekDate.week == 3)
        #expect(weekDate.weekday == 1)
    }

    @Test(arguments: [1, 2, 3, 4, 5, 6, 7])
    func `Create week date for all weekdays`(weekday: Int) throws {
        let weekDate = try ISO.`8601`.`1`.WeekDate(weekYear: 2024, week: 1, weekday: weekday)
        #expect(weekDate.weekday == weekday)
    }

    @Test
    func `Week dates with same values are equal`() throws {
        let wd1 = try ISO.`8601`.`1`.WeekDate(weekYear: 2024, week: 3, weekday: 1)
        let wd2 = try ISO.`8601`.`1`.WeekDate(weekYear: 2024, week: 3, weekday: 1)

        #expect(wd1 == wd2)
    }

    @Test
    func `Week dates with different values are not equal`() throws {
        let wd1 = try ISO.`8601`.`1`.WeekDate(weekYear: 2024, week: 3, weekday: 1)
        let wd2 = try ISO.`8601`.`1`.WeekDate(weekYear: 2024, week: 3, weekday: 2)

        #expect(wd1 != wd2)
    }
}

extension `ISO.8601.1.WeekDate Tests`.`Edge Case` {

    @Test(arguments: [0, 8, -1, 10])
    func `Reject invalid weekday`(weekday: Int) throws {
        #expect(throws: ISO.`8601`.`1`.WeekDate.Error.self) {
            _ = try ISO.`8601`.`1`.WeekDate(weekYear: 2024, week: 1, weekday: weekday)
        }
    }

    @Test
    func `Reject invalid week 0`() throws {
        #expect(throws: ISO.`8601`.`1`.WeekDate.Error.self) {
            _ = try ISO.`8601`.`1`.WeekDate(weekYear: 2024, week: 0, weekday: 1)
        }
    }

    @Test
    func `Reject week 53 in year with only 52 weeks`() throws {

        #expect(throws: ISO.`8601`.`1`.WeekDate.Error.self) {
            _ = try ISO.`8601`.`1`.WeekDate(weekYear: 2023, week: 53, weekday: 1)
        }
    }
}

extension `ISO.8601.1.WeekDate Tests`.Integration {

    @Test
    func `Convert week date to datetime`() throws {
        let weekDate = try ISO.`8601`.`1`.WeekDate(weekYear: 2024, week: 1, weekday: 1)
        let dateTime = try ISO.`8601`.`1`.DateTime(date: ISO.`8601`.`1`.CalendarDate(weekDate))

        #expect(dateTime.date.year == 2024 || dateTime.date.year == 2023)
    }

    @Test
    func `Week date conversion produces correct weekday`() throws {
        let weekDate = try ISO.`8601`.`1`.WeekDate(weekYear: 2024, week: 3, weekday: 2)
        let dateTime = try ISO.`8601`.`1`.DateTime(date: ISO.`8601`.`1`.CalendarDate(weekDate))

        #expect(dateTime.date.weekday.isoNumber == 2)
    }

    @Test
    func `Round-trip datetime to week date`() throws {
        let original = try ISO.`8601`.`1`.DateTime(year: 2024, month: 1, day: 15)
        let weekDate = ISO.`8601`.`1`.WeekDate(original.date)
        let converted = try ISO.`8601`.`1`.DateTime(date: ISO.`8601`.`1`.CalendarDate(weekDate))

        #expect(original.date.year == converted.date.year)
        #expect(original.date.month == converted.date.month)
        #expect(original.date.day == converted.date.day)
    }
}

extension `ISO.8601.1.WeekDate Tests`.`Edge Case` {

    @Test
    func `A week year has the weeks of the same year of the 400-year cycle, however large it is`() {
        #expect(ISO.`8601`.`1`.WeekDate.numberOfWeeks(inWeekYear: 2014) == 52)
        #expect(ISO.`8601`.`1`.WeekDate.numberOfWeeks(inWeekYear: 2015) == 53)
        #expect(ISO.`8601`.`1`.WeekDate.numberOfWeeks(inWeekYear: 2020) == 53)
        #expect(ISO.`8601`.`1`.WeekDate.numberOfWeeks(inWeekYear: UInt64.max) == 53)
        #expect(ISO.`8601`.`1`.WeekDate.numberOfWeeks(inWeekYear: Int.max) == ISO.`8601`.`1`.WeekDate.numberOfWeeks(inWeekYear: 2207))
        #expect(ISO.`8601`.`1`.WeekDate.numberOfWeeks(inWeekYear: Int.min) == ISO.`8601`.`1`.WeekDate.numberOfWeeks(inWeekYear: 2192))
        for year in -1...10_000 {
            #expect(ISO.`8601`.`1`.WeekDate.numberOfWeeks(inWeekYear: year) == ISO.`8601`.`1`.WeekDate.numberOfWeeks(inWeekYear: year + 400))
        }
    }

    @Test
    func `The first and the last day of the four-digit years have a week date, and the days beside them have none`() throws {
        let first = try ISO.`8601`.`1`.CalendarDate(year: 0, month: 1, day: 1)
        #expect(ISO.`8601`.`1`.WeekDate(first) == (try ISO.`8601`.`1`.WeekDate(weekYear: -1, week: 52, weekday: 6)))
        #expect(ISO.`8601`.`1`.CalendarDate(ISO.`8601`.`1`.WeekDate(first)) == first)
        let last = try ISO.`8601`.`1`.CalendarDate(year: 9_999, month: 12, day: 31)
        #expect(ISO.`8601`.`1`.WeekDate(last) == (try ISO.`8601`.`1`.WeekDate(weekYear: 9_999, week: 52, weekday: 5)))
        #expect(ISO.`8601`.`1`.CalendarDate(ISO.`8601`.`1`.WeekDate(last)) == last)
        #expect(throws: ISO.`8601`.`1`.WeekDate.Error.yearOutOfRange(-1)) { try ISO.`8601`.`1`.WeekDate(weekYear: -1, week: 52, weekday: 5) }
        #expect(throws: ISO.`8601`.`1`.WeekDate.Error.yearOutOfRange(9_999)) { try ISO.`8601`.`1`.WeekDate(weekYear: 9_999, week: 52, weekday: 6) }
        #expect(throws: ISO.`8601`.`1`.WeekDate.Error.yearOutOfRange(10_001)) { try ISO.`8601`.`1`.WeekDate(weekYear: 10_001, week: 1, weekday: 1) }
    }

    @Test
    func `Every day around a new year has a week date that leads back to it`() throws {
        for year in 1...9_999 {
            let start = try ISO.`8601`.`1`.CalendarDate(year: year, month: 1, day: 1).daysSinceUnixEpoch
            for days in start - 4...start + 4 {
                let date = try ISO.`8601`.`1`.CalendarDate(daysSinceUnixEpoch: days)
                let week = ISO.`8601`.`1`.WeekDate(date)
                let same = try ISO.`8601`.`1`.WeekDate(weekYear: week.weekYear, week: week.week, weekday: week.weekday)
                guard ISO.`8601`.`1`.CalendarDate(same) == date else {
                    Issue.record("\(date) is not \(week)")
                    return
                }
            }
        }
    }
}
