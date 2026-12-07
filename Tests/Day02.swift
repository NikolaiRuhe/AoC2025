import Testing
import AoCUtilities
import Foundation

/// Gift Shop
/// https://adventofcode.com/2025/day/2

struct Day02: AdventDay {
    struct Part1: AdventDayPart<Day02> {}
    struct Part2: AdventDayPart<Day02> {}

    var ranges: [ClosedRange<Int>]

    init(_ input: String) async throws {
        self.ranges = input
            .split(separator: "\n")
            .joined(separator: ",")
            .split(separator: ",")
            .map {
                let p = $0.split(separator: "-")
                return Int(p[0])! ... Int(p[1])!
            }
    }
}

extension Day02.Part1 {
    func calculateResult(for input: Input) -> Any {
        input
            .ranges
            .reduce(0) { $0 + $1.sumOfInvalidIDs }
    }

    @Test func example() async throws {
        try await check(exampleInput, yields: "1227775554")
    }

    @Test func result() async throws {
        try await checkMainInput(yields: "44487518055")
    }
}

extension Day02.Part2 {
    func calculateResult(for input: Input) -> Any {
        input
            .ranges
            .flatMap { Interval.splitByDigitCount(from: $0) }
            .filter { $0.digitCount >= 2 }
            .map { $0.sumOfFakeIDs }
            .reduce(0, +)
    }

    @Test func example() async throws {
        try await check(exampleInput, yields: "4174379265")
    }

    @Test func result() async throws {
        try await checkMainInput(yields: "53481866137")
    }
}

extension Int {
    var decimalDigitCount: Int {
        self == 0 ? 1 : Int(log10(Double(self))) + 1
    }

    static func max(withDecimalDigitCount count: Int) -> Int {
        (0 ..< count).reduce(1) { v, _ in v * 10} - 1
    }

    var leftDigitsLow: Int {
        let s = String(self)
        let d = s.count
        if d.isMultiple(of: 2) {
            let left = Int(s.dropLast(d / 2))!
            let right = Int(s.dropFirst(d / 2))!
            return left < right ? left + 1 : left
        }
        return (0 ..< d/2).reduce(into: 1) { r, _ in r *= 10}
    }

    var leftDigitsHigh: Int {
        let s = String(self)
        let d = s.count
        if d.isMultiple(of: 2) {
            let left = Int(s.dropLast(d / 2))!
            let right = Int(s.dropFirst(d / 2))!
            return left > right ? left - 1 : left
        }
        return (0 ..< d/2).reduce(into: 1) { r, _ in r *= 10} - 1
    }
}

extension ClosedRange<Int> {
    var washed: Self? {
        let dl = lowerBound.leftDigitsLow
        let du = upperBound.leftDigitsHigh
        if dl > du {
            return nil
        }
        return dl ... du
    }

    var sumOfInvalidIDs: Int {
        var result = 0
        for r in washed ?? (0 ... 0) {
            result += Int(String(r) + String(r))!
        }
        return result
    }
}

/// Integer number type that stores numbers as individual digits to an
/// arbitrary base. If every digit is the same, the number is considered an
/// invalid id.
fileprivate struct Number: Hashable, Comparable {
    var digits: [Int32] // digits are stored in decreasing significance.
    var base: Int32

    init(_ integerValue: Int, base: Int) {
        precondition(integerValue >= 10)
        precondition(base >= 10)
        var value = integerValue
        var digits: [Int32] = []
        while value != 0 {
            let div = value.quotientAndRemainder(dividingBy: Int(base))
            digits.append(Int32(div.remainder))
            value = div.quotient
        }
        digits = digits.reversed()
        assert(digits.count >= 2)
        self.digits = digits
        self.base = Int32(base)
    }

    init(_ pattern: Int32, count: Int, base: Int32) {
        self.base = base
        self.digits = Array(repeating: pattern, count: count)
    }

    var integerValue: Int {
        digits.reduce(0) { $0 * Int(base) + Int($1) }
    }

    static func < (lhs: borrowing Self, rhs: borrowing Self) -> Bool {
        precondition(lhs.base == rhs.base)
        precondition(lhs.digits.count == rhs.digits.count)
        let mismatch = zip(lhs.digits, rhs.digits).first { $0.0 != $0.1 }
        return mismatch.map { $0.0 < $0.1 } ?? false
    }

    var nextPattern: Self {
        var patternDigit = digits[0]
        let unequalDigit = digits
            .first(where: { $0 != patternDigit }) ?? patternDigit
        if unequalDigit >= patternDigit {
            patternDigit += 1
        }
        return Self(patternDigit, count: digits.count, base: base)
    }

    var isPattern: Bool {
        digits.dropFirst().allSatisfy { $0 == digits[0] }
    }
}

struct Interval {
    let range: ClosedRange<Int>
    let digitCount: Int

    init(range: ClosedRange<Int>, digitCount: Int) {
        self.range = range
        self.digitCount = digitCount
        assert(range.lowerBound.decimalDigitCount == digitCount)
        assert(range.upperBound.decimalDigitCount == digitCount)
    }

    // Split intervals, where lower and upper bound differ on digit count, to
    // multiple intervals with homogeneous digit counts.
    static func splitByDigitCount(from range: ClosedRange<Int>) -> [Self] {
        let lowerDigits = range.lowerBound.decimalDigitCount
        let upperDigits = range.upperBound.decimalDigitCount
        if lowerDigits == upperDigits {
            return [Self(range: range, digitCount: lowerDigits)]
        }

        var start = range.lowerBound
        var result: [Self] = []
        for digitCount in lowerDigits ... upperDigits {
            let max = if digitCount == upperDigits {
                range.upperBound
            } else {
                Int.max(withDecimalDigitCount: digitCount)
            }
            result.append(Self(range: start ... max, digitCount: digitCount))
            start = max + 1
        }
        return result
    }

    var sumOfFakeIDs: Int {
        var base = 1
        var fakeIDs: Set<Int> = []
        for patternSize in 1 ... (digitCount / 2) {
            base *= 10
            if digitCount.isMultiple(of: patternSize) {
                accumulateFakeIDs(base: base, fakeIDs: &fakeIDs)
            }
        }
        return fakeIDs.reduce(0, +)
    }

    func accumulateFakeIDs(base: Int, fakeIDs: inout Set<Int>) {
        var number = Number(range.lowerBound, base: base)
        assert((number.digits[0]) * 10 >= base)
        if number.isPattern { fakeIDs.insert(number.integerValue) }

        while true {
            number = number.nextPattern
            let value = number.integerValue
            if value > range.upperBound { break }
            fakeIDs.insert(value)
        }
    }
}

fileprivate let exampleInput = "11-22,95-115,998-1012,1188511880-1188511890,222220-222224,1698522-1698528,446443-446449,38593856-38593862,565653-565659,824824821-824824827,2121212118-2121212124"
