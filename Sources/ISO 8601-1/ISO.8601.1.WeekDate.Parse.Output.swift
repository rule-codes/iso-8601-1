extension ISO.`8601`.`1`.WeekDate.Parse {

    public struct Output: Sendable, Equatable {

        public let weekYear: Int

        public let week: Int

        public let weekday: Int

        @usableFromInline
        init(weekYear: Int, week: Int, weekday: Int) {
            self.weekYear = weekYear
            self.week = week
            self.weekday = weekday
        }
    }
}

extension ISO.`8601`.`1`.WeekDate.Parse.Output: Swift.Hashable where Input: Swift.Hashable {}
