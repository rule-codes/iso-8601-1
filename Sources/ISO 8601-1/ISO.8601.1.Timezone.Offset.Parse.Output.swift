extension ISO.`8601`.`1`.Timezone.Offset.Parse {

    public struct Output: Sendable, Equatable {

        public let totalSeconds: Int

        @usableFromInline
        init(totalSeconds: Int) {
            self.totalSeconds = totalSeconds
        }
    }
}

extension ISO.`8601`.`1`.Timezone.Offset.Parse.Output: Swift.Hashable where Input: Swift.Hashable {}
