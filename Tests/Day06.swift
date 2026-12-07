import Testing
import AoCUtilities

/// Trash Compactor
/// https://adventofcode.com/2025/day/6

struct Day06: AdventDay {
    struct Part1: AdventDayPart<Day06> {}
    struct Part2: AdventDayPart<Day06> {}

    var calculations: [ArraySlice<[Character]>]

    init(_ input: String) async throws {
        self.calculations = input
            .lines
            .map { Array($0) }
            .transposed
            .split { row in !row.contains { $0 != " " } }
    }
}

extension Day06.Part1 {
    func calculateResult(for input: Input) -> Any {
        input
            .calculations
            .map { $0.transposed }
            .map { column in
                let numbers = column
                    .dropLast()
                    .map { Int(String($0.filter { $0 != " " }))! }
                if column.last?.first == "+" {
                    return numbers.reduce(0, +)
                }
                return numbers.reduce(1, *)
            }
            .reduce(0, +)
    }

    @Test func example() async throws {
        try await check(sampleInput, yields: "4277556")
    }

    @Test func result() async throws {
        try await checkMainInput(yields: "6171290547579")
    }
}

extension Day06.Part2 {
    func calculateResult(for input: Input) -> Any {
        input
            .calculations
            .map { column in
                let numbers = column
                    .map { Int(String($0.dropLast().filter { $0 != " " }))! }
                if column.first?.last == "+" {
                    return numbers.reduce(0, +)
                }
                return numbers.reduce(1, *)
            }
            .reduce(0, +)
    }

    @Test func example() async throws {
        try await check(sampleInput, yields: "3263827")
    }

    @Test func result() async throws {
        try await checkMainInput(yields: "8811937976367")
    }
}

fileprivate let sampleInput = """
    123 328  51 64 
     45 64  387 23 
      6 98  215 314
    *   +   *   +  
    """
