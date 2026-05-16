import Foundation

struct DeadEndFillingAlgorithm: MazeSolvingAlgorithm {
    let name = "Dead End Filling"
    var floodValues: [[Int]]? { nil }

    private var plannedPath: [Position] = []
    private var pathIndex: Int = 0

    init() {}

    mutating func reset(maze: Maze, mouse: Mouse) {
        plannedPath = []
        pathIndex = 0
    }

    mutating func nextMove(mouse: Mouse, knownMaze: Maze, actualMaze: Maze) -> Direction? {
        if actualMaze.goals.contains(mouse.position) { return nil }

        // 경로가 있으면 따라감
        if pathIndex < plannedPath.count {
            let next = plannedPath[pathIndex]
            if let dir = directionFrom(mouse.position, to: next),
               !actualMaze.hasWall(at: mouse.position, direction: dir) {
                pathIndex += 1
                return dir
            }
            plannedPath = []; pathIndex = 0
        }

        // Dead End Filling: 막다른 길을 모두 제거한 뒤 BFS로 경로 추출
        guard let path = computePath(from: mouse.position, maze: actualMaze) else { return nil }
        plannedPath = path
        pathIndex = 0

        guard pathIndex < plannedPath.count else { return nil }
        let next = plannedPath[pathIndex]
        pathIndex += 1
        return directionFrom(mouse.position, to: next)
    }

    // 막다른 길 채우기 → 남은 셀에서 BFS 경로 계산
    private func computePath(from start: Position, maze: Maze) -> [Position]? {
        let size = Maze.size
        // 열린 이웃 수 계산
        var openCount = Array(repeating: Array(repeating: 0, count: size), count: size)
        var filled   = Array(repeating: Array(repeating: false, count: size), count: size)

        for r in 0..<size { for c in 0..<size {
            let pos = Position(col: c, row: r)
            openCount[r][c] = Direction.allCases.filter { !maze.hasWall(at: pos, direction: $0) }.count
        }}

        // 막다른 길 큐 (열린 이웃 1개, 시작/목표 제외)
        var queue = (0..<size).flatMap { r in (0..<size).map { c in Position(col: c, row: r) } }
            .filter { pos in
                openCount[pos.row][pos.col] == 1
                && pos != start
                && !maze.goals.contains(pos)
            }

        var head = 0
        while head < queue.count {
            let pos = queue[head]; head += 1
            guard !filled[pos.row][pos.col] else { continue }
            filled[pos.row][pos.col] = true

            // 인접 셀의 열린 이웃 수 감소
            for dir in Direction.allCases {
                guard !maze.hasWall(at: pos, direction: dir),
                      let neighbor = maze.neighbor(of: pos, direction: dir),
                      !filled[neighbor.row][neighbor.col] else { continue }
                openCount[neighbor.row][neighbor.col] -= 1
                if openCount[neighbor.row][neighbor.col] == 1
                    && neighbor != start
                    && !maze.goals.contains(neighbor) {
                    queue.append(neighbor)
                }
            }
        }

        // 채워지지 않은 셀만 통과하는 BFS 경로
        return bfsPath(from: start, goals: maze.goals, maze: maze, blocked: filled)
    }

    private func bfsPath(from start: Position, goals: Set<Position>,
                          maze: Maze, blocked: [[Bool]]) -> [Position]? {
        var frontier = [start]
        var cameFrom: [Position: Position] = [:]
        var visited = Set<Position>([start])

        while !frontier.isEmpty {
            let cur = frontier.removeFirst()
            if goals.contains(cur) {
                var path: [Position] = []
                var c = cur
                while c != start { path.append(c); c = cameFrom[c]! }
                return path.reversed()
            }
            for dir in Direction.allCases {
                guard !maze.hasWall(at: cur, direction: dir),
                      let next = maze.neighbor(of: cur, direction: dir),
                      !visited.contains(next),
                      !blocked[next.row][next.col] else { continue }
                visited.insert(next)
                cameFrom[next] = cur
                frontier.append(next)
            }
        }
        return nil
    }

    private func directionFrom(_ from: Position, to: Position) -> Direction? {
        Direction.allCases.first { $0.offset.dc == to.col - from.col && $0.offset.dr == to.row - from.row }
    }
}
