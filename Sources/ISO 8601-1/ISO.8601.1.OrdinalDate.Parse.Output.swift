extension ISO.`8601`.`1`.OrdinalDate.Parse {

    public struct Output: Sendable, Equatable {
        public let year: Int

        public let day: Int

        @usableFromInline
        init(year: Int, day: Int) {
            self.year = year
            self.day = day
        }
    }
}
