extension ISO.`8601`.`1`.Time.Parse {

    public struct Output: Sendable, Equatable {
        public let hour: Int
        public let minute: Int
        public let second: Int

        public let nanoseconds: Int

        @usableFromInline
        init(
            hour: Int,
            minute: Int,
            second: Int,
            nanoseconds: Int
        ) {
            self.hour = hour
            self.minute = minute
            self.second = second
            self.nanoseconds = nanoseconds
        }
    }
}

extension ISO.`8601`.`1`.Time.Parse.Output: Swift.Hashable where Input: Swift.Hashable {}
