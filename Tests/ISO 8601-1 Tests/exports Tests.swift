import ISO_8601_1
import Testing

@Suite
struct `exports Tests` {

    @Test
    func `a type of part 1 is read at its path through this module`() throws {
        let date = try ISO.`8601`.`1`.CalendarDate(year: 2024, month: 1, day: 15)

        #expect(date.extended == "2024-01-15")
    }
}
