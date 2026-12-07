import Testing
import AoCUtilities

/// Laboratories
/// https://adventofcode.com/2025/day/7

struct Day07: AdventDay {
    struct Part1: AdventDayPart<Day07> {}
    struct Part2: AdventDayPart<Day07> {}

    var grid: [[UInt8]]

    init(_ input: String) async throws {
        self.grid = input.lines.map { Array($0.utf8) }
    }
}

extension Day07.Part1 {
    func calculateResult(for input: Input) -> Any {
        let grid = input.grid
        let area = grid.coordinates
        let startPos = area.first { grid[$0] == .S }
        guard let startPos else { return 0 }
        let width = area.rowWidth

        var beams: Set<Int> = [startPos.col]
        var row = startPos.row + 1
        var splitCount = 0

        while row < grid.count {
            defer { row += 1 }

            var newBeams: Set<Int> = []
            for beamCol in beams {
                if grid[offset: row][offset: beamCol] == .dot {
                    newBeams.insert(beamCol)
                } else {
                    splitCount += 1
                    if beamCol - 1 >= 0 { newBeams.insert(beamCol - 1) }
                    if beamCol + 1 < width { newBeams.insert(beamCol + 1) }
                }
            }
            beams = newBeams
        }

        return splitCount
    }

    @Test func example() async throws {
        try await check(sampleInput, yields: "21")
    }

    @Test func result() async throws {
        try await checkMainInput(yields: "1662")
    }
}

extension Day07.Part2 {
    func calculateResult(for input: Input) -> Any {
        let grid = input.grid
        let area = grid.coordinates
        let startPos = area.first { grid[$0] == .S }
        guard let startPos else { return 0 }
        let width = area.rowWidth

        var beams: [Int: Int] = [startPos.col: 1]
        var row = startPos.row + 1

        while row < grid.count {
            defer { row += 1 }

            var newBeams: [Int: Int] = [:]
            for (beamCol, beamCount) in beams {
                if grid[offset: row][offset: beamCol] == .dot {
                    newBeams[beamCol, default: 0] += beamCount
                } else {
                    if beamCol - 1 >= 0 {
                        newBeams[beamCol - 1, default: 0] += beamCount
                    }
                    if beamCol + 1 < width {
                        newBeams[beamCol + 1, default: 0] += beamCount
                    }
                }
            }
            beams = newBeams
        }

        return beams.values.reduce(0, +)
    }

    @Test func example() async throws {
        try await check(sampleInput, yields: "40")
    }

    @Test func result() async throws {
        try await checkMainInput(yields: "40941112789504")
    }
}

fileprivate let sampleInput = """
    .......S.......
    ...............
    .......^.......
    ...............
    ......^.^......
    ...............
    .....^.^.^.....
    ...............
    ....^.^...^....
    ...............
    ...^.^...^.^...
    ...............
    ..^...^.....^..
    ...............
    .^.^.^.^.^...^.
    ...............
    """
