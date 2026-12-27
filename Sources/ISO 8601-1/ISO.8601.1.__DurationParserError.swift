public enum __DurationParserError: Swift::Error, Sendable, Equatable {

    case expectedP

    case emptyDuration

    case expectedComponentDesignator

    case componentOutOfOrder

    case weeksNotAlone

    case fractionNotOnSeconds

    case overflow

    case unexpectedTrailingInput
}
