import Foundation

struct OnlyPointAlgorithm: MazeSolvingAlgorithm {
    let name = "OnlyPoint"
    var floodValues: [[Int]]? { nil }

    mutating func reset(maze: Maze, mouse: Mouse) {}

    mutating func nextMove(mouse: Mouse, knownMaze: Maze, actualMaze: Maze) -> Direction? {
        if actualMaze.goals.contains(mouse.position) { return nil }

        // 현재 heading 기준 시계방향 순서: 전진 → 우 → 후 → 좌
        let heading = mouse.heading
        let clockwise: [Direction] = [
            heading,
            heading.rotatedRight,
            heading.opposite,
            heading.rotatedLeft
        ]

        // 1순위: 벽 없고 미방문 셀 (시계방향 순)
        for dir in clockwise {
            guard !actualMaze.hasWall(at: mouse.position, direction: dir) else { continue }
            if let next = actualMaze.neighbor(of: mouse.position, direction: dir),
               !knownMaze.cells[next.row][next.col].visited {
                return dir
            }
        }

        // 2순위: 모두 방문한 경우 → 시계방향 첫 번째 통로로 탈출
        for dir in clockwise {
            if !actualMaze.hasWall(at: mouse.position, direction: dir) {
                return dir
            }
        }

        return nil
    }
}
