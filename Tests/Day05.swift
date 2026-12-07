import Testing
import AoCUtilities

/// Cafeteria
/// https://adventofcode.com/2025/day/5

struct Day05: AdventDay {
    struct Part1: AdventDayPart<Day05> {}
    struct Part2: AdventDayPart<Day05> {}

    var ingredients: Ingredients

    init(_ input: String) async throws {
        self.ingredients = Ingredients(input)
    }
}

extension Day05.Part1 {
    func calculateResult(for input: Input) -> Any {
        input.ingredients.freshAvailable
    }

    @Test func example() async throws {
        try await check(sampleInput, yields: "3")
    }

    @Test func result() async throws {
        try await checkMainInput(yields: "896")
    }
}

extension Day05.Part2 {
    func calculateResult(for input: Input) -> Any {
        input.ingredients.freshCount
    }

    @Test func example() async throws {
        try await check(sampleInput, yields: "14")
    }

    @Test func result() async throws {
        try await checkMainInput(yields: "346240317247002")
    }
}

struct Ingredients {
    var freshRanges: [ClosedRange<Int>]
    let available: [Int]

    init(_ input: String) {
        let parts = input.split(separator: "\n\n")
        precondition(parts.count == 2)
        self.freshRanges = parts[0].lines.map {
            let p = $0.split(separator: "-")
            precondition(p.count == 2)
            return Int(p[0])! ... Int(p[1])!
        }
        self.available = parts[1].lines.map { Int($0)! }
    }

    var freshAvailable: Int {
        available.count { ingredient in
            freshRanges.contains { $0.contains(ingredient) }
        }
    }

    var freshCount: Int {
        let sortedRanges = freshRanges
            .sorted { $0.lowerBound < $1.lowerBound }

        var count = 0
        var carry: ClosedRange<Int>? = nil
        for range in sortedRanges {
            if let current = carry {
                if range.lowerBound > current.upperBound + 1 {
                    count += current.count
                    carry = range
                } else {
                    let upper = max(current.upperBound, range.upperBound)
                    carry = current.lowerBound ... upper
                }
            } else {
                carry = range
            }
        }
        count += carry?.count ?? 0
        return count
    }
}

fileprivate let sampleInput = """
    3-5
    10-14
    16-20
    12-18

    1
    5
    8
    11
    17
    32
    """
