import Foundation

struct DijkstraAlgorithm: MazeSolvingAlgorithm {
    let name = "Dijkstra"
    var floodValues: [[Int]]? { nil }

    private var plannedPath: [Position] = []
    private var pathIndex: Int = 0
    private static let turnPenalty: Double = 0.5  // 방향 전환 시 추가 비용

    init() {}

    mutating func reset(maze: Maze, mouse: Mouse) {
        plannedPath = []
        pathIndex = 0
    }

    mutating func nextMove(mouse: Mouse, knownMaze: Maze, actualMaze: Maze) -> Direction? {
        if knownMaze.goals.contains(mouse.position) { return nil }

        if pathIndex < plannedPath.count {
            let next = plannedPath[pathIndex]
            if let dir = directionFrom(mouse.position, to: next),
               !actualMaze.hasWall(at: mouse.position, direction: dir) {
                pathIndex += 1
                return dir
            }
            plannedPath = []; pathIndex = 0
        }

        guard let path = dijkstra(from: mouse.position, heading: mouse.heading,
                                   goals: knownMaze.goals, maze: knownMaze) else { return nil }
        plannedPath = path
        pathIndex = 0

        guard pathIndex < plannedPath.count else { return nil }
        let next = plannedPath[pathIndex]
        pathIndex += 1
        return directionFrom(mouse.position, to: next)
    }

    // 방향 전환 패널티 포함 Dijkstra
    private func dijkstra(from start: Position, heading: Direction,
                           goals: Set<Position>, maze: Maze) -> [Position]? {
        struct State: Comparable {
            let pos: Position
            let dir: Direction
            let cost: Double
            static func < (a: State, b: State) -> Bool { a.cost < b.cost }
        }

        var dist: [Position: Double] = [start: 0]
        var cameFrom: [Position: Position] = [:]
        var heap = [State(pos: start, dir: heading, cost: 0)]

        while !heap.isEmpty {
            heap.sort()
            let cur = heap.removeFirst()

            if goals.contains(cur.pos) {
                var path: [Position] = []
                var p = cur.pos
                while p != start { path.append(p); p = cameFrom[p]! }
                return path.reversed()
            }

            if cur.cost > (dist[cur.pos] ?? .infinity) { continue }

            for dir in Direction.allCases {
                if maze.hasKnownWall(at: cur.pos, direction: dir) { continue }
                guard let next = maze.neighbor(of: cur.pos, direction: dir) else { continue }
                let penalty = dir == cur.dir ? 0.0 : Self.turnPenalty
                let newCost = cur.cost + 1.0 + penalty
                if newCost < (dist[next] ?? .infinity) {
                    dist[next] = newCost
                    cameFrom[next] = cur.pos
                    heap.append(State(pos: next, dir: dir, cost: newCost))
                }
            }
        }
        return nil
    }

    private func directionFrom(_ from: Position, to: Position) -> Direction? {
        Direction.allCases.first { $0.offset.dc == to.col - from.col && $0.offset.dr == to.row - from.row }
    }
}
