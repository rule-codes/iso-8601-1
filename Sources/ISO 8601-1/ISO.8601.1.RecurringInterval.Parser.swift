public import ASCII
public import ASCII_Grammar
public import Byte
public import Cursor
import Parser

extension ISO.`8601`.`1`.RecurringInterval {

    public struct Parser<Input: Cursor.`Protocol`>: Sendable
    where Input.Element == Byte, Input.Failure == Never {

        @inlinable
        public init() {}
    }
}

extension ISO.`8601`.`1`.RecurringInterval.Parser: Parsing {

    public typealias Failure = __RecurringIntervalParserError

    @inlinable
    public func parse(_ input: inout Input) throws(Failure) -> ISO.`8601`.`1`.RecurringInterval {
        guard input.advance(past: .R) else { throw .expectedR }
        let repetitions = try Self.repetitions(&input)
        guard input.advance(past: .slash) else { throw .expectedSlash }
        let interval: ISO.`8601`.`1`.Interval
        do throws(__IntervalParserError) {
            interval = try ISO.`8601`.`1`.Interval.Parser<Input>().parse(&input)
        } catch {
            throw .intervalError(error)
        }
        return ISO.`8601`.`1`.RecurringInterval(repetitions: repetitions.map { Cardinal(UInt(bitPattern: $0)) }, interval: interval)
    }
}

extension ISO.`8601`.`1`.RecurringInterval.Parser {

    @usableFromInline
    static func repetitions(_ input: inout Input) throws(Failure) -> Int? {
        guard input.upcoming()?.isDigit == true else { return nil }
        do throws(ASCII.Decimal.Error) {
            return try ASCII.Decimal.Parser<Input, Int>().parse(&input)
        } catch {
            throw .overflow
        }
    }
}

extension ISO.`8601`.`1`.RecurringInterval.Parser: Swift.Equatable where Input: Swift.Equatable {}
extension ISO.`8601`.`1`.RecurringInterval.Parser: Swift.Hashable where Input: Swift.Hashable {}
