import Foundation

struct FloodFillAlgorithm: MazeSolvingAlgorithm {
    let name = "Flood Fill"

    private(set) var distanceMap: [[Int]] = []
    var floodValues: [[Int]]? { distanceMap.isEmpty ? nil : distanceMap }

    private var goals: Set<Position> = []

    init() {}

    mutating func reset(maze: Maze, mouse: Mouse) {
        goals = maze.goals
        distanceMap = computeDistances(knownMaze: maze)
    }

    mutating func nextMove(mouse: Mouse, knownMaze: Maze, actualMaze: Maze) -> Direction? {
        // 목표 도달 확인
        if knownMaze.goals.contains(mouse.position) { return nil }

        // 새 벽이 발견되었을 수 있으므로 거리 맵 재계산
        distanceMap = computeDistances(knownMaze: knownMaze)

        let pos = mouse.position
        let currentDist = distanceMap[pos.row][pos.col]

        // 현재 거리가 Int.max이면 막혀 있음
        if currentDist == Int.max { return nil }

        // 인접 셀 중 가장 낮은 거리값으로 이동
        var bestDir: Direction? = nil
        var bestDist = currentDist

        for dir in Direction.allCases {
            guard !knownMaze.hasKnownWall(at: pos, direction: dir) else { continue }
            guard let next = knownMaze.neighbor(of: pos, direction: dir) else { continue }
            let d = distanceMap[next.row][next.col]
            if d < bestDist {
                bestDist = d
                bestDir = dir
            }
        }

        // 더 낮은 거리가 없으면 모든 방향 중 최소값 (벽 재스캔 후 재계산 필요)
        if bestDir == nil {
            // 실제 벽 기준으로 재스캔 강제
            var updatedMaze = knownMaze
            updatedMaze.scanWalls(at: pos, from: actualMaze)
            distanceMap = computeDistances(knownMaze: updatedMaze)
            for dir in Direction.allCases {
                guard !updatedMaze.hasKnownWall(at: pos, direction: dir) else { continue }
                guard let next = updatedMaze.neighbor(of: pos, direction: dir) else { continue }
                let d = distanceMap[next.row][next.col]
                if d < distanceMap[pos.row][pos.col] {
                    bestDir = dir
                    break
                }
            }
        }

        return bestDir
    }

    // BFS로 목표 셀부터 거리값 계산 (알려진 벽 기준)
    private func computeDistances(knownMaze: Maze) -> [[Int]] {
        let size = Maze.size
        var dist = Array(repeating: Array(repeating: Int.max, count: size), count: size)
        var queue: [Position] = []

        for goal in knownMaze.goals {
            dist[goal.row][goal.col] = 0
            queue.append(goal)
        }

        var head = 0
        while head < queue.count {
            let cur = queue[head]; head += 1
            let curDist = dist[cur.row][cur.col]

            for dir in Direction.allCases {
                // 알려진 벽이 있으면 통과 불가
                if knownMaze.hasKnownWall(at: cur, direction: dir) { continue }
                guard let next = knownMaze.neighbor(of: cur, direction: dir) else { continue }
                if dist[next.row][next.col] == Int.max {
                    dist[next.row][next.col] = curDist + 1
                    queue.append(next)
                }
            }
        }
        return dist
    }
}
