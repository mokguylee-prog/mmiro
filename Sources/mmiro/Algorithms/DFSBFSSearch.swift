import Foundation

struct BFSDFSAlgorithm: MazeSolvingAlgorithm {
    let useBFS: Bool
    var name: String { useBFS ? "BFS" : "DFS" }
    var floodValues: [[Int]]? { nil }

    init(useBFS: Bool) { self.useBFS = useBFS }

    private var plannedPath: [Position] = []
    private var pathIndex: Int = 0

    mutating func reset(maze: Maze, mouse: Mouse) {
        plannedPath = []
        pathIndex = 0
    }

    mutating func nextMove(mouse: Mouse, knownMaze: Maze, actualMaze: Maze) -> Direction? {
        if actualMaze.goals.contains(mouse.position) { return nil }

        // 계획된 경로가 있으면 다음 스텝 실행
        if pathIndex < plannedPath.count {
            let nextPos = plannedPath[pathIndex]
            // 벽에 막혔으면 재탐색
            if let dir = directionFrom(mouse.position, to: nextPos),
               !actualMaze.hasWall(at: mouse.position, direction: dir) {
                pathIndex += 1
                return dir
            }
            plannedPath = []
            pathIndex = 0
        }

        // 현재 위치에서 전체 탐색 실행
        guard let path = search(from: mouse.position, goals: actualMaze.goals, maze: actualMaze) else {
            return nil
        }
        plannedPath = path
        pathIndex = 0

        guard pathIndex < plannedPath.count else { return nil }
        let nextPos = plannedPath[pathIndex]
        pathIndex += 1
        return directionFrom(mouse.position, to: nextPos)
    }

    // BFS 또는 DFS로 start → goals 최단(BFS) / 임의(DFS) 경로 탐색
    private func search(from start: Position, goals: Set<Position>, maze: Maze) -> [Position]? {
        var frontier: [Position] = [start]
        var visited = Set<Position>([start])
        var cameFrom: [Position: Position] = [:]

        while !frontier.isEmpty {
            let current = useBFS ? frontier.removeFirst() : frontier.removeLast()

            if goals.contains(current) {
                return reconstructPath(to: current, from: start, cameFrom: cameFrom)
            }

            for dir in Direction.allCases {
                if maze.hasWall(at: current, direction: dir) { continue }
                guard let next = maze.neighbor(of: current, direction: dir) else { continue }
                guard !visited.contains(next) else { continue }
                visited.insert(next)
                cameFrom[next] = current
                frontier.append(next)
            }
        }
        return nil
    }

    private func reconstructPath(to goal: Position, from start: Position,
                                  cameFrom: [Position: Position]) -> [Position] {
        var path: [Position] = []
        var current = goal
        while current != start {
            path.append(current)
            guard let prev = cameFrom[current] else { break }
            current = prev
        }
        return path.reversed()
    }

    private func directionFrom(_ from: Position, to: Position) -> Direction? {
        let dc = to.col - from.col
        let dr = to.row - from.row
        return Direction.allCases.first { $0.offset.dc == dc && $0.offset.dr == dr }
    }
}
