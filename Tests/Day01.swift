import Testing
import AoCUtilities

/// Secret Entrance
/// https://adventofcode.com/2025/day/1

struct Day01: AdventDay {
    struct Part1: AdventDayPart<Day01> {}
    struct Part2: AdventDayPart<Day01> {}

    var rotations: [Int]

    init(_ input: String) async throws {
        self.rotations = input
            .lines
            .map {
                let value = Int($0.dropFirst())!
                return switch $0.first {
                case "L": -value
                case "R": value
                default: fatalError("unexpected character")
                }
            }
    }
}

extension Day01.Part1 {
    func calculateResult(for input: Input) -> Any {
        var result = 0
        var position = 50

        for rotation in input.rotations {
            position += rotation
            if position.isMultiple(of: 100) { result += 1 }
        }
        return result
    }

    @Test func example() async throws {
        try await check(exampleInput, yields: "3")
    }

    @Test func result() async throws {
        try await checkMainInput(yields: "1031")
    }
}

extension Day01.Part2 {
    func calculateResult(for input: Input) -> Any {
        var result = 0
        var position = 50
        for rotation in input.rotations {
            let t = rotation > 0 ? 1 : -1
            for _ in 0 ..< abs(rotation) {
                position += t
                if position.isMultiple(of: 100) {
                    result += 1
                }
            }
        }
        return result
    }

    @Test func example() async throws {
        try await check(exampleInput, yields: "6")
    }

    @Test func result() async throws {
        try await checkMainInput(yields: "5831")
    }
}

fileprivate func rotations(of input: String) -> [Int] {
    input.split(separator: "\n").map {
        let value = Int($0.dropFirst())!
        return switch $0.first {
        case "L": -value
        case "R": value
        default: fatalError("unexpected character")
        }
    }
}

fileprivate let exampleInput = """
  L68
  L30
  R48
  L5
  R60
  L55
  L1
  L99
  R14
  L82
  """
