import Testing
import AoCUtilities

/// Playground
/// https://adventofcode.com/2025/day/8

struct Day08: AdventDay {
    struct Part1: AdventDayPart<Day08> {}
    struct Part2: AdventDayPart<Day08> {}

    fileprivate var playground: Playground

    init(_ input: String) async throws {
        self.playground = Playground(input)
    }
}

extension Day08.Part1 {
    func calculateResult(for input: Input) -> Any {
        input.playground.productOfThreeLargestCircuits
    }

    @Test func example() async throws {
        try await check(sampleInput, yields: "40") {
            $0.playground.closestBoxes = 10
        }
    }

    @Test func result() async throws {
        try await checkMainInput(yields: "62186")
    }
}

extension Day08.Part2 {
    func calculateResult(for input: Input) -> Any {
        input.playground.wallDistance
    }

    @Test func example() async throws {
        try await check(sampleInput, yields: "25272")
    }

    @Test func result() async throws {
        try await checkMainInput(yields: "8420405530")
    }
}

fileprivate struct Playground {
    var boxes: [Coord3]
    var closestBoxes: Int = 1000

    init(_ input: String) {
        self.boxes = input.lines.map { Coord3($0) }
    }

    func formPairs() -> [BoxPair] {
        var pairs: [BoxPair] = []
        for n in 0 ..< (boxes.endIndex - 1) {
            let pos = boxes[n]
            for m in (n + 1) ..< boxes.endIndex {
                let dist = boxes[m].squareDist(from: pos)
                pairs.append(BoxPair(box1: Int32(n), box2: Int32(m), distance: dist))
            }
        }
        return pairs.sorted { $0.distance < $1.distance }
    }

    typealias Circuit = Set<Int32>

    func formCircuits(pairs: [BoxPair]) -> ([Circuit], BoxPair?) {
        var circuits: [Circuit] = []

        for pair in pairs {
            var circuitIndex1: Int?
            var circuitIndex2: Int?
            for i in circuits.indices {
                if circuits[i].contains(pair.box1) {
                    circuitIndex1 = i
                    if circuitIndex2 != nil { break }
                }
                if circuits[i].contains(pair.box2) {
                    circuitIndex2 = i
                    if circuitIndex1 != nil { break }
                }
            }

            if let circuitIndex1 {
                if let circuitIndex2 {
                    if circuitIndex1 != circuitIndex2 {
                        circuits[circuitIndex1].formUnion(circuits[circuitIndex2])
                        circuits.remove(at: circuitIndex2)
                    }
                } else {
                    circuits[circuitIndex1].insert(pair.box2)
                }
            } else {
                if let circuitIndex2 {
                    circuits[circuitIndex2].insert(pair.box1)
                } else {
                    circuits.append(.init([pair.box1, pair.box2]))
                }
            }

            if circuits.count == 1 && circuits[0].count == boxes.count {
                return (circuits, pair)
            }
        }

        return (circuits, nil)
    }

    var productOfThreeLargestCircuits: Int {
        let pairs = formPairs().prefix(closestBoxes)
        let (circuits, _) = formCircuits(pairs: Array(pairs))

        return circuits
            .map { $0.count }
            .sorted()
            .reversed()
            .prefix(3)
            .reduce(1, *)
    }

    var wallDistance: Int {
        let pairs = formPairs()
        let (_, pair) = formCircuits(pairs: Array(pairs))
        guard let pair else { fatalError() }
        return boxes[Int(pair.box1)].x * boxes[Int(pair.box2)].x
    }
}

typealias Coord3 = SIMD3<Int>

extension Coord3 {
    init(_ input: Substring) {
        let parts = input.split(separator: ",")
        self.init(x: Int(parts[0])!, y: Int(parts[1])!, z: Int(parts[2])!)
    }

    func squareDist(from other: Self) -> Int {
        let dist = self &- other
        return (dist.x * dist.x) + (dist.y * dist.y) + (dist.z * dist.z)
    }
}

fileprivate struct BoxPair {
    var box1: Int32
    var box2: Int32
    var distance: Int
}

fileprivate let sampleInput = """
    162,817,812
    57,618,57
    906,360,560
    592,479,940
    352,342,300
    466,668,158
    542,29,236
    431,825,988
    739,650,466
    52,470,668
    216,146,977
    819,987,18
    117,168,530
    805,96,715
    346,949,466
    970,615,88
    941,993,340
    862,61,35
    984,92,344
    425,690,689
    """
