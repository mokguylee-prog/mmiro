import Foundation

struct AStarAlgorithm: MazeSolvingAlgorithm {
    let name = "A*"
    var floodValues: [[Int]]? { nil }

    private var plannedPath: [Position] = []
    private var pathIndex: Int = 0

    mutating func reset(maze: Maze, mouse: Mouse) {
        plannedPath = []
        pathIndex = 0
    }

    mutating func nextMove(mouse: Mouse, knownMaze: Maze, actualMaze: Maze) -> Direction? {
        if knownMaze.goals.contains(mouse.position) { return nil }

        // 경로가 없거나 현재 위치가 계획 경로와 다르면 재계산
        if plannedPath.isEmpty || pathIndex >= plannedPath.count ||
           plannedPath[pathIndex] != mouse.position {
            guard let path = findPath(from: mouse.position, knownMaze: knownMaze) else {
                return nil
            }
            plannedPath = path
            pathIndex = 1  // index 0은 현재 위치
        }

        guard pathIndex < plannedPath.count else { return nil }
        let nextPos = plannedPath[pathIndex]
        pathIndex += 1

        // 현재 위치 → 다음 위치 방향 계산
        return directionFrom(mouse.position, to: nextPos)
    }

    private func findPath(from start: Position, knownMaze: Maze) -> [Position]? {
        let goals = knownMaze.goals
        guard !goals.isEmpty else { return nil }

        // 가장 가까운 목표로 A*
        let target = goals.min(by: { $0.manhattanDistance(to: start) < $1.manhattanDistance(to: start) })!

        struct Node: Comparable {
            let pos: Position
            let g: Int
            let h: Int
            var f: Int { g + h }
            static func < (a: Node, b: Node) -> Bool { a.f < b.f }
        }

        var openSet: [Node] = [Node(pos: start, g: 0, h: start.manhattanDistance(to: target))]
        var cameFrom: [Position: Position] = [:]
        var gScore: [Position: Int] = [start: 0]

        while !openSet.isEmpty {
            openSet.sort()
            let current = openSet.removeFirst()
            let pos = current.pos

            if goals.contains(pos) {
                // 경로 복원
                var path = [pos]
                var p = pos
                while let prev = cameFrom[p] {
                    path.append(prev)
                    p = prev
                }
                return path.reversed()
            }

            for dir in Direction.allCases {
                if knownMaze.hasKnownWall(at: pos, direction: dir) { continue }
                guard let next = knownMaze.neighbor(of: pos, direction: dir) else { continue }
                let tentativeG = (gScore[pos] ?? Int.max) + 1
                if tentativeG < (gScore[next] ?? Int.max) {
                    cameFrom[next] = pos
                    gScore[next] = tentativeG
                    let h = next.manhattanDistance(to: target)
                    openSet.append(Node(pos: next, g: tentativeG, h: h))
                }
            }
        }
        return nil
    }

    private func directionFrom(_ from: Position, to: Position) -> Direction? {
        let dc = to.col - from.col
        let dr = to.row - from.row
        for dir in Direction.allCases {
            if dir.offset.dc == dc && dir.offset.dr == dr { return dir }
        }
        return nil
    }
}
