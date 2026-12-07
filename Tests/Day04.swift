import Testing
import AoCUtilities

/// Printing Department
/// https://adventofcode.com/2025/day/4

struct Day04: AdventDay {
    struct Part1: AdventDayPart<Day04> {}
    struct Part2: AdventDayPart<Day04> {}

    var grid: [[Bool]]

    init(_ input: String) async throws {
        self.grid = input
            .lines
            .map { $0.map { $0 == "@"} }

    }
}

extension Day04.Part1 {
    func calculateResult(for input: Input) -> Any {
        let grid = input.grid
        let area = grid.coordinates
        return area.count { coord in
            guard grid[coord] else { return false }
            let neighbors = coord.neighbors_8.count {
                area.contains($0) && grid[$0]
            }
            return neighbors < 4
        }
    }

    @Test func example() async throws {
        try await check(sampleInput, yields: "13")
    }

    @Test func result() async throws {
        try await checkMainInput(yields: "1502")
    }
}

extension Day04.Part2 {
    func calculateResult(for input: Input) -> Any {
        var grid = input.grid
        var result = 0
        while true {
            let area = grid.coordinates
            let rolls = area.filter { coord in
                guard grid[coord] else { return false }
                let neighbors = coord.neighbors_8.count {
                    area.contains($0) && grid[$0]
                }
                return neighbors < 4
            }
            let count = rolls.count
            if count == 0 { return result }
            result += count
            for roll in rolls {
                grid[roll] = false
            }
        }
    }

    @Test func example() async throws {
        try await check(sampleInput, yields: "43")
    }

    @Test func result() async throws {
        try await checkMainInput(yields: "9083")
    }
}

fileprivate let sampleInput = """
    ..@@.@@@@.
    @@@.@.@.@@
    @@@@@.@.@@
    @.@@@@..@.
    @@.@@@@.@@
    .@@@@@@@.@
    .@.@.@.@@@
    @.@@@.@@@@
    .@@@@@@@@.
    @.@.@@@.@.
    """
