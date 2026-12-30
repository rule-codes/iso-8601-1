extension ISO.`8601`.`1`.CalendarDate.Parse {

    public struct Output: Sendable, Equatable {
        public let year: Int
        public let month: Int
        public let day: Int

        @usableFromInline
        init(year: Int, month: Int, day: Int) {
            self.year = year
            self.month = month
            self.day = day
        }
    }
}

extension ISO.`8601`.`1`.CalendarDate.Parse.Output: Swift.Hashable where Input: Swift.Hashable {}
