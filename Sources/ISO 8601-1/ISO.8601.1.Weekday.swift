extension ISO.`8601`.`1` {

    public enum Weekday: Int, Sendable, Hashable, CaseIterable {
        case sunday = 0
        case monday = 1
        case tuesday = 2
        case wednesday = 3
        case thursday = 4
        case friday = 5
        case saturday = 6
    }
}

extension ISO.`8601`.`1`.Weekday {

    public init?(isoNumber: some BinaryInteger) {
        guard let isoNumber = Int(exactly: isoNumber), (1...7).contains(isoNumber) else { return nil }
        self.init(rawValue: isoNumber % 7)
    }

    public init?(gregorianNumber: some BinaryInteger) {
        guard let gregorianNumber = Int(exactly: gregorianNumber) else { return nil }
        self.init(rawValue: gregorianNumber)
    }

    init(daysSinceUnixEpoch days: Int) {
        self =
            switch (days % 7 + 11) % 7 {
            case 0: .sunday
            case 1: .monday
            case 2: .tuesday
            case 3: .wednesday
            case 4: .thursday
            case 5: .friday
            default: .saturday
            }
    }

    public var isoNumber: Int {
        self == .sunday ? 7 : rawValue
    }

    public var gregorianNumber: Int {
        rawValue
    }
}

#if !hasFeature(Embedded)
    extension ISO.`8601`.`1`.Weekday: Codable {}
#endif
