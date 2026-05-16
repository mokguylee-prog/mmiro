import Foundation

struct WallFollowerAlgorithm: MazeSolvingAlgorithm {
    let followLeft: Bool
    var name: String { followLeft ? "Left Wall Follower" : "Right Wall Follower" }
    var floodValues: [[Int]]? { nil }

    mutating func reset(maze: Maze, mouse: Mouse) {}

    mutating func nextMove(mouse: Mouse, knownMaze: Maze, actualMaze: Maze) -> Direction? {
        if actualMaze.goals.contains(mouse.position) { return nil }

        let heading = mouse.heading
        // 우선순위: 선호하는 벽 방향 → 직진 → 반대 회전 → 유턴
        let preferred = followLeft ? heading.rotatedLeft : heading.rotatedRight
        let opposite  = followLeft ? heading.rotatedRight : heading.rotatedLeft

        for dir in [preferred, heading, opposite, heading.opposite] {
            if !actualMaze.hasWall(at: mouse.position, direction: dir) {
                return dir
            }
        }
        return nil
    }
}
