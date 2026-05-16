import Foundation

struct TremauxAlgorithm: MazeSolvingAlgorithm {
    let name = "Tremaux"
    var floodValues: [[Int]]? { nil }

    // 각 (셀, 진입방향) 쌍의 방문 횟수 (0·1·2)
    private var markCount: [Position: [Direction: Int]] = [:]

    init() {}

    mutating func reset(maze: Maze, mouse: Mouse) {
        markCount = [:]
    }

    mutating func nextMove(mouse: Mouse, knownMaze: Maze, actualMaze: Maze) -> Direction? {
        if actualMaze.goals.contains(mouse.position) { return nil }

        let pos = mouse.position
        let heading = mouse.heading

        // 현재 위치에서 이동 가능한 방향
        let openDirs = Direction.allCases.filter {
            !actualMaze.hasWall(at: pos, direction: $0)
        }

        // 각 방향의 mark 수
        func mark(_ dir: Direction) -> Int {
            markCount[pos]?[dir] ?? 0
        }

        // 미방문(0) 방향 우선
        let unvisited = openDirs.filter { mark($0) == 0 }
        if let chosen = unvisited.first {
            addMark(at: pos, direction: chosen)
            return chosen
        }

        // 막다른 길(열린 방향이 오직 왔던 방향뿐)
        let backDir = heading.opposite
        if openDirs.count == 1, openDirs[0] == backDir {
            addMark(at: pos, direction: backDir)
            return backDir
        }

        // 교차점 — 1회 방문 방향 중 왔던 방향이 아닌 것
        let once = openDirs.filter { $0 != backDir && mark($0) == 1 }
        if let chosen = once.first {
            addMark(at: pos, direction: chosen)
            return chosen
        }

        // 모두 2회 이상 → 왔던 방향으로 백트래킹
        addMark(at: pos, direction: backDir)
        return backDir
    }

    private mutating func addMark(at pos: Position, direction: Direction) {
        markCount[pos, default: [:]][direction, default: 0] += 1
    }
}
