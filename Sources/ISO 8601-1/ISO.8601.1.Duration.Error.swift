extension ISO.`8601`.`1`.Duration {

    public enum Error: Swift::Error, Equatable {

        case componentOutOfRange(Int)

        case nanosecondsOutOfRange(Int)
    }
}

extension ISO.`8601`.`1`.Duration.Error: Swift.Hashable {}
