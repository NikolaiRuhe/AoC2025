import Testing
import AoCUtilities

/// Lobby
/// https://adventofcode.com/2025/day/3

struct Day03: AdventDay {
    struct Part1: AdventDayPart<Day03> {}
    struct Part2: AdventDayPart<Day03> {}

    var lines: [Substring]

    init(_ input: String) async throws {
        self.lines = input.lines
    }
}

extension Day03.Part1 {
    func calculateResult(for input: Input) -> Any {
        input
            .lines
            .map { $0.joltage2 }
            .reduce(0, +)
    }

    @Test func example() async throws {
        try await check("987654321111111", yields: "98")
        try await check("811111111111119", yields: "89")
        try await check("234234234234278", yields: "78")
        try await check("818181911112111", yields: "92")
    }

    @Test func result() async throws {
        try await checkMainInput(yields: "16973")
    }
}

extension Day03.Part2 {
    func calculateResult(for input: Input) -> Any {
        input
            .lines
            .map { $0.joltage(12) }
            .reduce(0, +)
    }

    @Test func example() async throws {
        try await check("987654321111111", yields: "987654321111")
        try await check("811111111111119", yields: "811111111119")
        try await check("234234234234278", yields: "434234234278")
        try await check("818181911112111", yields: "888911112111")
    }

    @Test func result() async throws {
        try await checkMainInput(yields: "168027167146027")
    }
}

extension Substring {
    var joltage2: Int {
        let joltages = self.compactMap { Int(String($0)) }
        guard joltages.count > 1 else { return 0 }
        let highDigit = joltages.dropLast().max()!
        let index = joltages.firstIndex(of: highDigit)!
        let lowDigit = joltages[(index + 1)...].max()!
        return highDigit * 10 + lowDigit
    }

    func joltage(_ count: Int) -> Int {
        let joltages = self.compactMap { Int(String($0)) }
        guard joltages.count >= count else { return 0 }
        var start = joltages.startIndex
        var result = 0
        for digit in 0 ..< count {
            let end = joltages.endIndex - (count - digit - 1)
            let range = joltages[start ..< end]
            let max = range.max()!
            result *= 10
            result += max
            let index = range.firstIndex { $0 == max }!
            start = index + 1
        }
        return result
    }
}
