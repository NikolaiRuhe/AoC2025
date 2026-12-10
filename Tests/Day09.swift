import Testing
import AoCUtilities

/// Movie Theater
/// https://adventofcode.com/2025/day/9

struct Day09: AdventDay {
    struct Part1: AdventDayPart<Day09> {}
    struct Part2: AdventDayPart<Day09> {}

    var redTiles: [Coord]

    init(_ input: String) async throws {
        self.redTiles = input
            .lines
            .map { Coord($0)! }
    }
}

extension Day09.Part1 {
    func calculateResult(for input: Input) -> Any {
        input.maximumRedTileCornerArea
    }

    @Test func example() async throws {
        try await check(sampleInput, yields: "50")
    }

    @Test func result() async throws {
        try await checkMainInput(yields: "4750297200")
    }
}

extension Day09.Part2 {
    func calculateResult(for input: Input) -> Any {
        input.maximumRedGreenTileCornerArea
    }

    @Test func example() async throws {
        try await check(sampleInput, yields: "24")
    }

    @Test func result() async throws {
        try await checkMainInput(yields: "<#expected result#>")
    }
}

extension Day09 {
    var maximumRedTileCornerArea: Int {
        var max = Int.min
        for m in 0 ..< redTiles.count - 1 {
            let tile1 = redTiles[m]
            for n in (m + 1) ..< redTiles.count {
                let tile2 = redTiles[n]
                let dist = tile2 - tile1
                let area = (abs(dist.row) + 1) * (abs(dist.col) + 1)
                if area > max { max = area }
            }
        }
        return max
    }

    var maximumRedGreenTileCornerArea: Any {
        let turnSense = calculateTurnSense()
        return turnSense
    }

    func calculateTurnSense() -> TurnSense {
        var previous = redTiles.last!
        var previousDirection: Direction? = nil
        var ccwTurns = 0

        for index in redTiles.indices {
            let current = redTiles[index]
            let diff = current - previous
            assert((diff.row == 0) != (diff.col == 0)) // exactly one is zero
            let direction = diff.direction
            if previousDirection != direction {
                if let previousDirection {
                    ccwTurns += TurnSense(
                        from: previousDirection,
                        to: direction
                    ).rawValue
                }
                previousDirection = direction
            }
            previous = current
        }
        return ccwTurns > 0 ? .ccw : .cw
    }
}

enum TurnSense: Int {
    case cw = -1
    case ccw = 1

    init(from dir1: Direction, to dir2: Direction) {
        if dir1.cw == dir2 {
            self = .cw
        } else {
            assert(dir1.ccw == dir2)
            self = .ccw
        }
    }
}

fileprivate extension Coord {
    var direction: Direction {
        if row > 0 { .s }
        else if row < 0 { .n }
        else if col > 0 { .e }
        else { .w }
    }
}

fileprivate let sampleInput = """
7,1
11,1
11,7
9,7
9,5
2,5
2,3
7,3
"""
